# 🌄 Landslide Susceptibility Mapping Project

This repository contains **MATLAB** scripts to perform landslide susceptibility mapping using deep neural networks on geospatial raster data.

---

## 📂 Included Files

- `resize.m` - Preprocess and resize raw raster TIFF datasets.
- `resizedmapping.m` - Train neural network and generate susceptibility maps from resized raster features.
- `uttarakhand_susceptibility_map_nn_colored.png` - Example output susceptibility map image.

---

## 🚀 Getting Started: How to Use This Project

### 1️⃣ Download and Prepare Your Input Data

You will need the following **raster datasets** (TIFF format) for your study area, for example Uttarakhand:

- Elevation
- Slope
- Aspect
- Stream Power Index (SPI)
- Topographic Wetness Index (TWI)
- Normalized Difference Vegetation Index (NDVI)
- Distance to Rivers
- Soil Type

Additionally, prepare a CSV file containing landslide locations (latitude and longitude).

---

### 2️⃣ Organize Your Data Structure

Place your data as follows before running:

[Project Root]/
├── Dataset/ ← Place original TIFF raster files here
│ ├── Uttarakhand_Elevation.tif
│ ├── Uttarakhand_Slope.tif
│ └── (etc.)
├── Landlsides.csv ← Landslide points CSV
├── resize.m
└── resizedmapping.m


---

### 3️⃣ Run Preprocessing

Run `resize.m` in MATLAB. This script will:

- Resize all TIFF rasters inside `Dataset/` to a standard dimension (default: 500×500).
- Create a new folder `resized_Dataset/` with resized raster TIFF files.
- Extract raster feature values for landslide points and save to `landslide_features.csv`.

---

### 4️⃣ Train Model and Generate Map

Run `resizedmapping.m` in MATLAB. This script will:

- Load the resized raster data and the features CSV.
- Generate random negative samples from the raster data.
- Train a deep neural network for landslide susceptibility classification.
- Create and save a colored susceptibility raster map (`uttarakhand_susceptibility_map_nn_colored.png`).
- Display accuracy metrics.

---

## ⚠️ Important Notes

- **Data NOT included:** Original TIFF raster files and landslide CSV are not included due to size. Download or prepare these datasets before running.
- Make sure to run preprocessing (`resize.m`) **before** training and mapping (`resizedmapping.m`).
- This framework can be adapted to other regions or geospatial classification tasks with appropriate data.

---

## 🛠️ Requirements

- MATLAB (preferably with Image Processing Toolbox)
- Basic knowledge of MATLAB scripting and geographic data processing

---

## 📞 Contact & Contributions

Feel free to raise issues or submit pull requests. Contact the project owner for collaborative opportunities.

---

## 📜 License

*Specify your preferred license here* (e.g., MIT, GPLv3, etc.)

---

Thank you for checking out this repository! 😊



