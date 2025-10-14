Landslide Susceptibility Mapping Project
This repository contains MATLAB code for landslide susceptibility mapping using deep neural networks. The two main scripts are:

resize.m: Preprocess and resize raw raster data (TIFF files) to a manageable resolution.

resizedmapping.m: Train a neural net on resized raster features and landslide points, generate susceptibility maps.

An example susceptibility map image (uttarakhand_susceptibility_map_nn_colored.png) is also included to illustrate the expected output.

How to Use This Repository
1. Download and Prepare Your Data
This project requires geospatial raster data and landslide location data.

Obtain the following TIFF raster datasets for your area of interest (example: Uttarakhand):

Elevation

Slope

Aspect

SPI (Stream Power Index)

TWI (Topographic Wetness Index)

NDVI (Normalized Difference Vegetation Index)

Distance to Rivers

Soil Type

Obtain landslide location data as a CSV or shape file containing latitude and longitude.

2. Organize Your Data
Place all the original high-resolution TIFF files in a folder named Dataset/.

Place your landslide points CSV in the project root directory or specify its path in the script.

3. Run resize.m
This script will resize the raster data in Dataset/ to a fixed dimension (default 500x500) for computational efficiency.

It will generate a resized_Dataset/ folder containing resized TIFF files.

It also generates a landslide_features.csv with feature vectors extracted from resized rasters using landslide point locations.

4. Run resizedmapping.m
This script loads the features CSV and resized TIFFs.

It generates random negative samples from raster pixels for classification.

It trains a neural net to predict landslide susceptibility.

It outputs a colored susceptibility map PNG (uttarakhand_susceptibility_map_nn_colored.png) and displays accuracy.

5. Results
Use the generated susceptibility map for analysis and visualization.

Modify scripts to tune neural network parameters or input data paths as needed.

Notes
Raw TIFF files and large data are not included here. You need to provide your own data as per above or use the data provided in the google drive link 

The preprocessing step (resize.m) must be run before mapping.

This pipeline is designed for Landslide susceptibility but can be adapted to other geospatial classification tasks.

Dependencies
MATLAB (with Image Processing Toolbox recommended)

Basic knowledge of MATLAB scripting and geospatial data handling

Contact
For questions or collaboration, feel free to open issues or contact the repo owner.
