---
sort: 3
---

# Accessing Full Data Set

## Overview 

The 2024 SI Data Fitting Challenge will test the ability of SI data processing and spectral analysis pipelines to create accurate metabolite maps from simulated MRSI data contaminated by noise, residual water signals, and unsuppressed lipid signals. In order to accommodate various forms of fitting, including machine learning-based methods that need labeled training data, the Challenge includes 24 training data sets, each consisting of noise and nuisance signal
contaminated FID-MRSI data, anatomical structural image, and B0 inhomogeneity map along with the ground truth of the metabolite concentration maps, metabolite signals (after removal of macromolecular signals) and nuisance signals (residual water and unsuppressed lipid signals). Separate testing data that have slightly different spectral artifacts will be released in July for evaluation and comparison.

### 1. Basic Outline of the Data Sets

- There will be 24 training data sets, each consisting of noise and nuisance signal contaminated FID-MRSI data, anatomical structural image, and B0 inhomogeneity map along with the ground truth of the metabolite concentration maps, metabolite signals (after removal of macromolecular signals) and nuisance signals (residual water and unsuppressed lipid signals).
- Separate testing data that have slightly different spectral artifacts will be released in July and will be used for testing and scoring each Team.

### 2. Challenge Data Access

Box folder links will be emailed to each Team as data is released. As with the Example Data, the Training and Test data folders will contain subdirectories with the MRI/FID-MRSI data in NIfTI and NIfTI-MRS formats as well as MATLAB .mat format.
 

Image data files provided in NIfTI format, (nx, ny, nz) array:
- xxx_mri_t1w_mpr.nii.gz - T1w image stack
- xxx_mri_b0_map.nii.gz - B0 map (in Hz) image stack
- xxx_brain_mask.nii.gz - Brain mask image stack
- Metabolite area ground truth maps (x18, one for each metabolite basis set)
  - xxx_mrs_metab_result_naa.nii.gz
  - xxx_mrs_metab_result_tcho.nii.gz
  - xxx_mrs_metab_result_tcr.nii.gz
  - xxx_mrs_metab_result_lac.nii.gz
 
Spectral data files provided in NIfTI-MRS format array:
- xxx_mrs_fids_si_data.nii.gz – (x,t)-space data for FID-MRSI data acquisition with the following parameters
  - matrix = 64,64,32,384 (nx,ny,nz,nt)
  - TR/TE = 450ms/1.66 ms
  - dwell time = 0.83 ms
  - center frequency = 127.7 MHz
  - All data formats have been co-registered
- xxx_mrs_fids_metabolites.nii.gz - (x,t)-space data of ideal fitted metabolite signals after removal of macromolecular signals and nuisance signals
- xxx_mrs_fids_nuisance.nii.gz - (x,t)-space data of ‘nuisance' signals

The same data are also provided in an MATLAB .mat file (xxx_all.mat)
- **B0map** (64x64x32) - B0 map in Hz
- **Iref** (64x64x32) - T1w image at the resolution of the metabolite maps
- **brainMask** (64x64x32) - Brain mask
- **metaMap** (64x64x32x16) - Metabolite area ground truth maps of the following metabolites, respectively: 'Asp'; 'GABA'; 'Gln'; 'Glu'; 'Lac'; 'Lac41'; 'NAA'; 'NAAG'; 'PE'; ';PE40'; 'Tau'; 'mIns'; 'sIno'; 'tCho'; 'tCr'; 'tCr39';
- **xtAll** (64x64x32x384) - (x,t)-space data for FID-MRSI data
- **xtMeta** (64x64x32x384) - (x,t)-space data of ideal fitted metabolite signals after removal of macromolecular signals and nuisance signals
- **xtNuisance** (64x64x32x384) - (x,t)-space data of ‘nuisance'; signals

The .mat file includes the following additional information
- **IrefHr** (128x128x64) – High-resolution T1w image
- **VtMM** (10x386) – The first to the ninth row of VtMM contains the temporal basis functions of macromolecular signals for t = 0, , …, 385 , where = 0.83 ms is the dwell time. The last row contains the basis of Cr at 3.9 ppm as a reference.
- **Vt** (16x386) – The temporal basis functions of the following metabolites for t = 0, , …, 385:
  'Asp'; 'GABA'; 'Gln'; 'Glu'; 'Lac'; 'Lac41'; 'NAA'; 'NAAG'; 'PE'; 'PE40'; 'Tau'; 'mIns'; 'sIno'; 'tCho'; 'tCr'; 'tCr39';
- **t** (1x384) – Time domain sampling grid of the MRSI data, i.e., t = 2 , 3 , …, 385
- **hzpppm** – Herz per ppm
- **ppmoff** – Offset for display purpose

Note that in the context of this Challenge, the area is defined as the following:

$$s(n\delta t) = \sum_{m=1}^M c_m g_m(n\delta t), n= 2, ..., 384$$

where $`s(n\delta t)`$ is the time-domain signal, $`c_m`$ is the area of the m-th metabolite or macromolecular signal, $`\delta t`$ denotes a signal decay function, and $`g_m`$ is the temporal basis function of the m-th metabolite or macromolecular signal stored in Vt and VtMM.

If you have trouble accessing the data, or other questions, please email us at **fittingchallenge2024@gmail.com**

