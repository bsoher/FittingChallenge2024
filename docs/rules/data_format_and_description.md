---
sort: 2
---

# An Example Data Set and How to Read It

## Overview 

The 2024 SI Data Fitting Challenge will test the ability of SI data processing and spectral analysis pipelines to create accurate metabolite maps from simulated SI data. The simulated data is based on real world segmented brain shapes and tissue contents. Variability in water, lipid and B0 field inhomogeneity have been included. 

High resolution SI data sets have been sampled to lower resolution data sets that simulate FID-SI dat acquisitions.  24 simulated data sets will be included in the Challenge to accomodate various forms of fitting, including those that need training data sets. 

### What are We Offering Here

Using the link below, you can download one example data set similar to the ones that will be provided in the Fitting Challenge. This gives you a chance to understand what the scale and complexity of the data processing and analysis might look like.

### Example Data Set Description

Use [this link to access the Example Data Box folder](https://duke.box.com/s/ybwrhzg8f35s4vt46c0wyjw3v8w5kmbi) hosted by Dr. Soher at Duke. The folder has MRI and SI data files in NIfTI and NIfTI-MRS data formats, respectively. 

Image data files provided in NIfTI format, (nx, ny, nz) array:
- **mri_t1w_mpr.nii.gz** - T1w image stack 
- **mri_b0_map.nii.gz** - B0 map image stack 
- **mri_brain_mask.nii.gz** - Brain mask image stack 
- Metabolite area ground truth maps (x18, one for each metabolite basis set)
  - **mri_metabolite_result_naa.nii.gz**
  - **mri_metabolite_result_tcho.nii.gz**
  - **mri_metabolite_result_tcr.nii.gz**
  - **mri_metabolite_result_lac.nii.gz**
  - etc.

Spectral data files provided in NIfTI-MRS format, (nx, ny, nz, nt) array:
- **mrs_fid_si_data.nii.gz** - k-space data for FID-SI data acquisition
  - TR/TE = 450ms/1ms
  - sweepwidth=1250khz
  - center frequency offset = -2.0 ppm
  - center frequencey = 127.8 MHz
  - matrix = 64,64,32,384 (x,y,z,t)
  - FID-SI data was created using the T1w images, so it is co-localized with the various MRI image stacks
- **mrs_fids_metabolites.nii.gz** - k-space data of ideal fitted metabolite signals 
- **mrs_fids_nuisance.nii.gz** - k-space data of 'nuisance' signals
- Metabolite basis files
  - matrix = 1,1,1,12500 (nx,ny,nz,nt)
  - one file for each metabolite (so 18 files with metabolite abbreviation in filename)
    - **mrs_basis_naa.nii.gz**
    - **mrs_basis_tcr.nii.gz**
    - **mrs_basis_glu.nii.gz**
    - etc.
  - note, that some metabolites have been 'split' into two parts for resonance groups at or above 3.9 ppm (Lac, PE, Cr) that may be affected by water suppression


### Example Data Set Format 

As mentioned before, we are using NIfTI and NIfTI-MRS data formats to store our MRI and FID-SI data files, respectively.  

To help out folks unfamiliar with the NIfTI-MRS formats, we have included example Python and Matlab code that show how to access the FID-SI (NIfTI-MRS) data. [And, here is a link to the main reference site for NIfTI-MRS format](https://wtclarke.github.io/mrs_nifti_standard/index.html). 

The load_nifti_mrs.py file contain comments to explain the method. It requires the following library to use: [https://nipy.org/nibabel/](https://nipy.org/nibabel/)

The load_nifti_mrs.m file contain comments to explain the method. It requires the following library to use: [https://github.com/xiangruili/dicm2nii](https://github.com/xiangruili/dicm2nii)  

If you have trouble accessing the data, or other questions, please email us at **fittingchallenge2024@gmail.com**


