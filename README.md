# 🌄 Landslide Susceptibility Mapping Project

This repository contains MATLAB scripts and datasets for landslide susceptibility mapping using deep neural networks on geospatial raster data.

---

## 📂 Included Files

- `resize.m` - Preprocess and resize raw raster TIFF datasets.
- `resizedmapping.m` - Train neural network and generate susceptibility maps from resized raster features.
- `Dataset/` - Contains resized TIFF raster files (labeled as original) all scaled to 500×500 resolution and `Landlsides.csv` for landslide locations.
- `uttarakhand_susceptibility_map_nn_colored.png` - Example output susceptibility map image.

---

## 🚀 Getting Started: How to Use This Project

### 1️⃣ Dataset Description

The `Dataset/` folder contains the following:

- TIFF files representing various geospatial factors such as Elevation, Slope, Aspect, SPI, TWI, NDVI, Distance to Rivers, Soil Type, etc.
- **Important:** These TIFF files are **resized versions scaled to 500×500 resolution** but are labeled with the original filenames for convenience.
- `Landlsides.csv`: CSV file containing landslide point data (latitude and longitude).

### 2️⃣ Organize Your Data Structure

The dataset is included in the repository, so no external download is needed. Please note the files within `Dataset/` are resized to 500×500 pixels, which reduces size and computation while maintaining spatial patterns.

Folder structure:
[Project Root]/
├── Dataset/
│ ├── Uttarakhand_Elevation.tif
│ ├── Uttarakhand_Slope.tif
│ ├── Landlsides.csv
│ └── (other TIFF files at 500×500 resolution)
├── resize.m
├── resizedmapping.m
└── ...   


### 3️⃣ Run Preprocessing

Run `resize.m` to further preprocess or adjust data if desired. This script expects TIFF files of size 500×500 in `Dataset/`.

### 4️⃣ Train Model and Generate Susceptibility Map

Run `resizedmapping.m` in MATLAB. This script will:

- Load resized TIFF raster data and features.
- Generate negative samples, train the neural net, and output susceptibility maps.
- Evaluate model accuracy.

---

## ⚠️ Notes

- The TIFF data files are resized to 500×500 resolution, labeled as originals.
- Preprocessing script expects these resized dimensions.
- Adapt pipeline and dataset accordingly if using other resolutions or datasets.

---

## 🛠️ Requirements

- MATLAB (preferably with Image Processing Toolbox)
- Basic knowledge of MATLAB scripting and geographic data processing

---

## 📞 Contact & Contributions

Feel free to raise issues or submit pull requests. Contact the project owner for collaborative opportunities.

---



Thank you for checking out this repository! 😊







