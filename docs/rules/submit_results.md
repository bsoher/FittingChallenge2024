---
sort: 4
---

# How to Submit Results

## Results should be submitted in NIfTI and NIfTI-MRS data formats 

We have provided example code for reading/writing NIfTI-MRS data file in the [Box Folder containing the Example Dataset](https://duke.box.com/s/ybwrhzg8f35s4vt46c0wyjw3v8w5kmbi) (see [Example Data Page](data_format_and_description.md))

- Maps of parametric results (metabolite areas, B0 maps, etc.) should be saved to 32 bit float NIfTI data format at the same **spatial resolution** as the FID-SI data.  
- Example fitted spectra for metabolite, baseline, or macromolecule signals should be saved to NIfTI-MRS data formats.
- Results files should be named using the following pattern
  - \<unique id>_\<parameter map name>.nii
  - ex. 1001_area_naa.nii or 1001_area_mins.nii and so on. 
  - The list of parameter map names includes:
    - area_asp, area_gaba, area_gln, area_glu
    - area_lac, area_lac41, area_mins
    - area_naa, area_naag, area_pe, area_pe40
    - area_sino, area_tau, area_tcho, area_tcr, area_tcr39
- Load results files into your Team's Box folder.
- Results files can be changed (uploaded/deleted) as often as needed up to the Results Deadline.




