clc; clearvars; close all;

%% =========================
%% 1. DEFINE DATA FILES
%% =========================
% GeoTIFF rasters exported from GEE
tifFiles = { ...
  'Dataset/Uttarakhand_Elevation.tif', ...
  'Dataset/Uttarakhand_Slope.tif', ...
  'Dataset/Uttarakhand_Aspect.tif', ...
  'Dataset/Uttarakhand_PlanCurvature.tif', ...
  'Dataset/Uttarakhand_SPI.tif', ...
  'Dataset/Uttarakhand_TWI.tif', ...
  'Dataset/Uttarakhand_NDVI.tif', ...
  'Dataset/Uttarakhand_Rainfall.tif', ...
  'Dataset/Uttarakhand_DistanceRivers.tif', ...
  'Dataset/Uttarakhand_DistanceRoads.tif', ...
  'Dataset/Uttarakhand_SoilType.tif', ...
  'Dataset/Uttarakhand_DrainageDensity.tif', ...
  'Dataset/Uttarakhand_FaultsDistance.tif' ...
};

nFeatures = numel(tifFiles);

% Landslide inventory  (binary mask geometry)
lsInvShp = 'Landslide Polygon.shp';

% Output CSV folder
csvFolder = 'Dataset/CSV/';
if ~exist(csvFolder,'dir'), mkdir(csvFolder); end

%% =========================
%% 2. LOAD & STACK RASTERS
%% =========================
%% 2. LOAD & STACK RASTERS
% Initialize cell array to hold each raster
A = cell(1, nFeatures);

% Read each GeoTIFF into A{k}
for k = 1:nFeatures
    [img, R] = readgeoraster(tifFiles{k});
    A{k} = double(img);
end

% Now all rasters are in A, so you can get the reference size:
[rows, cols] = size(A{1});
features = zeros(rows, cols, nFeatures);

% Pad or crop to match A{1} size, then stack
for k = 1:nFeatures
    [r, c] = size(A{k});
    dr = rows - r;
    dc = cols - c;
    if dr>0 || dc>0
        A{k}(r+dr, c+dc) = NaN;
    end
    if dr<0 || dc<0
        A{k} = A{k}(1:rows, 1:cols);
    end
    features(:,:,k) = A{k};
end

%% =========================
%% 3. EXPORT PIXEL STACK TO CSV
%% =========================`
%N = rows*cols;
%flat = reshape(features, [N, nFeatures]);
%valid = all(~isnan(flat),2);
%writematrix(flat, fullfile(csvFolder,'FeatureStack.csv'));
%fprintf('Exported %d pixels × %d features to CSV.\n', size(flat,1), nFeatures);



%% =========================
%% 4. LOAD LANDSLIDE POINTS FROM CSV
%% =========================
% Load landslide points CSV (assumed columns: longitude, latitude)
% Load landslide inventory points from CSV
% Make sure to adapt the column indices below based on your CSV structure
T = readtable('C:\Users\ASUS TUF\Documents\Matlab Project\Dataset\Landlsides .csv');  % Use readtable for named columns

lon = T.CENT_X;   % Longitude (X)
lat = T.CENT_Y;   % Latitude (Y)

[rowIdx, colIdx] = geographicToDiscrete(R, lat, lon);

mask = false(rows, cols);
for i = 1:length(rowIdx)
    r = rowIdx(i);
    c = colIdx(i);
    if r >= 1 && r <= rows && c >= 1 && c <= cols
        mask(r, c) = true;
    end
end


[rows, cols] = size(A{1});
N = rows * cols;


%% =========================
%% 5. SAMPLE TRAIN DATA (no change needed)
%% =========================
Ntrain = 2500;
roiIdx = find(mask);
sel = roiIdx(randperm(numel(roiIdx), min(Ntrain,numel(roiIdx))));
[rowIdx,colIdx] = ind2sub([rows,cols], sel);
Xtrain = zeros(numel(sel), nFeatures);
Ytrain = ones(numel(sel),1);  % landslide=1
for k = 1:nFeatures
    tmp = features(:,:,k);
    Xtrain(:,k) = tmp(sel);
end
% Sample equal number of non-landslide points
bgIdx = find(~mask);
selBg = bgIdx(randperm(numel(bgIdx), numel(sel)));
Xbg = zeros(numel(selBg), nFeatures);
Ybg = zeros(numel(selBg),1);
for k = 1:nFeatures
    tmp = features(:,:,k);
    Xbg(:,k) = tmp(selBg);
end
% Combine
X = [Xtrain; Xbg];
Y = [Ytrain; Ybg];
% Export training CSVs for record
writematrix(X, fullfile(csvFolder,'trainDATA.csv'));
writematrix(Y, fullfile(csvFolder,'trainLABELS.csv'));
fprintf('Exported training data and labels.\n');

%% =========================
%% 6. TRAIN NEURAL NETWORK
%% =========================
net = cascadeforwardnet(24);
net.trainParam.epochs = 40;
net.trainParam.lr = 0.01;
net.trainParam.max_fail = 6;
net.trainParam.mc = 0.1;

[net,~] = train(net, X', Y');
Ypred = net(X');
perf = perform(net, Y', Ypred);
fprintf('Neural net trained. Performance = %.4f\n', perf);

%% =========================
%% 7. PREDICT SUSCEPTIBILITY MAP
%% =========================
% Flatten all pixels, predict, then reshape
Xall = reshape(features, [N, nFeatures])';
Yall = net(Xall);
Ymap = reshape(Yall', [rows, cols]);

%% =========================
%% 8. VISUALIZE & SAVE RESULT
%% =========================
figure; 
imagesc(R.XWorldLimits, R.YWorldLimits, Ymap);
set(gca,'YDir','normal');
colorbar; title('Landslide Susceptibility');
xlabel('Longitude'); ylabel('Latitude');

% Save as GeoTIFF
geotiffwrite('Dataset/Uttarakhand_Susceptibility.tif', Ymap, R);

%% =========================
%% 9. HELPER: SEGMENT IMAGE (if needed)
%% =========================
function [BW, masked] = segmentImage(I)
    if size(I,3)==3
        gray = rgb2gray(I);
    else
        gray = I;
    end
    level = graythresh(gray);
    BW = imbinarize(gray, level);
    masked = I;
    masked(repmat(~BW,[1,1,size(I,3)])) = 0;
end
