---
sort: 3
---

# Accessing Full Data Set

## Overview 

The 2024 SI Data Fitting Challenge will test the ability of SI data processing and spectral analysis pipelines to create accurate metabolite maps from simulated SI data. The simulated data is based on real world segmented brain shapes and tissue contents. Variability in water, lipid and B0 field inhomogeneity have been included. 

High resolution SI data sets have been sampled to lower resolution data sets that simulate FID-SI dat acquisitions. There are 24 simulated data sets that are included in the Challenge to accomodate various forms of fitting, including those that need training data sets. 

### 1. Basic Outline of the Data Sets

- There will eventually be 24 data sets released, each containing MRI/FID-SI data. 
- These will be released in 2 tranches.
  - One set for training (if your method needs it, or you just want to practice) will contain ground-truth values for metabolite areas. These will be release June 3.
  - The second set will be used for testing and scoring each Team. These will be release July 5.
- A variety of water, lipid and lineshape/B0 artifacts are included in the 24 data sets.
- Just FYI, there may be a few types/extents of artifacts in test/scoring data sets that are NOT included in the training data.


### 2. Challenge Data Access

Box folder links will be emailed to each Team as data is released. As with the Example Data, the Training and Test data folders will contain subdirectories with the MRI/FID-SI data in NIfTI and NIfTI-MRS formats
 

MRI data files provided:
- T1w image stack 
- B0 map image stack
- GM/WM segmentation image stacks

FID-SI data file parameters:
- k-space data for FID-SI data acquisition
- TR/TE = 2s/5ms
- sweepwidth=5khz
- matrix = 64,64,32,512 (x,y,z,t)
- FID-SI data was created using the T1w images, so it is co-localized with the various MRI image stacks 

**Training data is currently available in .mat file format. Data in .nii file format will be available soon.**

If you have trouble accessing the data, or other questions, please email us at **fittingchallenge2024@gmail.com**

