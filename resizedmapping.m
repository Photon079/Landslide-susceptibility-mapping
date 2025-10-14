% Load your feature matrix
data = readmatrix('landslide_features.csv');
num_cols = size(data,2);

X = data(:,1:num_cols-2); % Raster features only
Y = ones(size(X,1),1);    % All are landslide (label = 1)

% Generate same count of negative samples
Nneg = size(X,1); rows=500; cols=500;
neg_samples=[]; rng(1); % For reproducibility

for i = 1:Nneg
    r = randi(rows); c = randi(cols);
    vals = zeros(1,num_cols-2);
    for k = 1:(num_cols-2)
        ras = double(imread(['resized_Dataset/resized_' erase(erase(filenames{k},'Dataset/'), '.tif') '.tif']));
        vals(k) = ras(r,c);
    end
    neg_samples = [neg_samples; vals];
end
Yneg = zeros(Nneg,1);

% Combine, randomize
X_full = [X; neg_samples];
Y_full = [Y; Yneg];
idx = randperm(numel(Y_full));
X_full = X_full(idx,:)';
Y_full = Y_full(idx)';



hidden_layer_size = 20;          
net = patternnet(hidden_layer_size);

% Train (use GPU if available)
[net,tr] = train(net, X_full, Y_full);






% Stack ALL raster pixels for prediction (see previous step)
all_pixels = zeros(rows*cols, num_cols-2);
for k = 1:(num_cols-2)
    ras = double(imread(['resized_Dataset/resized_' erase(erase(filenames{k},'Dataset/'), '.tif') '.tif']));
    all_pixels(:,k) = reshape(ras, [rows*cols,1]);
end

Y_all_pred = net(all_pixels'); % Returns probabilities
sus_map = reshape(Y_all_pred, [rows,cols]);


%labeling and displaying  the map
figure;
imagesc(sus_map); axis image off;
colormap(jet); colorbar;
title('Uttarakhand Landslide Susceptibility (Deep Neural Network)');


% Predict on all training data
Y_pred = net(X_full);                 % Get predicted probabilities
Y_pred_labels = round(Y_pred);        % Convert to {0,1} labels

% Calculate accuracy
accuracy = sum(Y_pred_labels == Y_full) / numel(Y_full);
fprintf('Neural Net Accuracy: %.3f\n', accuracy);




% Normalize map for colormap indexing
norm_map = mat2gray(sus_map);
idx_map = round(norm_map * 255) + 1; % [1,256] for jet colormap

% Create jet colormap
jet_map = jet(256);

% Convert to RGB image using colormap
rgb_img = ind2rgb(idx_map, jet_map);

% Save RGB image as PNG
imwrite(rgb_img, 'uttarakhand_susceptibility_map_nn_colored.png');



