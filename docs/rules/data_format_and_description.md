---
sort: 3
---

# Fitting Challenge 2024 Data Format and Description

## Overview 

The 2024 SI Data Fitting Challenge will test the ability of SI data processing and spectral analysis pipelines to create accurate metabolite maps from simulated SI data. The simulated data is based on real world segmented brain shapes and tissue contents. Variability in water, lipid and B0 field inhomogeneity have been included. 

High resolution SI data sets have been sampled to lower resolution data sets that simulate FID-SI dat acquisitions.  There are 24 simulated data sets that are included in the Challenge to accomodate various forms of fitting, including those that need training data sets. 

### What are We Offereing Here

Using the link below, you can take a look at an example data set similar to the ones that will be provided in the Fitting Challenge. This gives folks a chance to understand what the scale and complexity of the data processing and analysis might look like.

### Example Data Set Description, Format and Link

The link below is to a folder on a Box drive hosted by Dr. Soher at Duke. The folder has MRI and SI data files in NIfTI and NIfTI-MRS data formats, respectively. 

MRI data files provide:
- T1w stack of images
- B0 maps
- GM/WM segmentation

SI data files provide:
- k-space data for an FID-SI data acquisitions
- TR/TE = 2s/5ms
- sweepwidth=5khz
- matrix = 64,64,32,512 (x,y,z,t)




