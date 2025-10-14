
clc; clearvars; close all;

% --- Resize all rasters (as you already do) ---
targetRows = 500; % adjust as needed
targetCols = 500;
filenames =  { ...
  'Dataset/Uttarakhand_Elevation.tif', ...
  'Dataset/Uttarakhand_Slope.tif', ...
  'Dataset/Uttarakhand_Aspect.tif', ...
  'Dataset/Uttarakhand_SPI.tif', ...
  'Dataset/Uttarakhand_TWI.tif', ...
  'Dataset/Uttarakhand_NDVI.tif', ...
  'Dataset/Uttarakhand_DistanceRivers.tif', ...
  'Dataset/Uttarakhand_SoilType.tif', ...
};
output_folder = 'resized_Dataset';
if ~exist(output_folder, 'dir')
    mkdir(output_folder);
end

for i = 1:length(filenames)
    raster = double(imread(filenames{i}));
    raster_resized = imresize(raster, [targetRows, targetCols], 'bilinear');
    [~, name, ext] = fileparts(filenames{i});
    output_name = ['resized_' name ext];
    imwrite(uint16(raster_resized), fullfile(output_folder, output_name));
end

% --- Load landslide points CSV ---
T = readtable('Dataset/Landlsides.csv','ReadVariableNames',false);
lon = double(T.Var9); % Longitude
lat = double(T.Var10); % Latitude
valid = ~(isnan(lon) | isnan(lat));
lon = lon(valid);
lat = lat(valid);

% --- Load parameter rasters ---
nFeatures = length(filenames);
A = cell(1, nFeatures);
for k = 1:nFeatures
    f = fullfile(output_folder, ['resized_' erase(filenames{k}, 'Dataset/')]);
    A{k} = double(imread(f));
end
rows = size(A{1},1); cols = size(A{1},2);

% --- Find mapping bounding box (safe but tight fit) ---
lon_min = min(lon)-0.01;
lon_max = max(lon)+0.01;
lat_min = min(lat)-0.01;
lat_max = max(lat)+0.01;

% --- Extract raster features for each landslide point ---
features = [];
for i = 1:length(lat)
    col = round(1 + (cols-1)*(lon(i)-lon_min)/(lon_max-lon_min));
    row = round(1 + (rows-1)*(lat_max-lat(i))/(lat_max-lat_min));
    if row >= 1 && row <= rows && col >= 1 && col <= cols
        vals = zeros(1, nFeatures);
        for k = 1:nFeatures
            vals(k) = A{k}(row, col);
        end
        features = [features; vals, lon(i), lat(i)];
    end
end

% --- Write feature matrix CSV (columns: all raster features, lon, lat) ---
writematrix(features,'landslide_features.csv');
disp(['Feature CSV written: ', num2str(size(features,1)), ' rows × ', num2str(size(features,2)), ' columns']);
