# 2024 MRSI Challenge synthetic dataset: code

Code for the synthetic 3D MRSI brain dataset of the 2024 ISMRM MRS Study Group
challenge on MRSI data processing and quantification: tools to read, inspect
and score the data, the basis sets, and the code that generated the data.

The dataset (24 training and 8 testing datasets with ground truth) is on
Zenodo (https://doi.org/10.5281/zenodo.21890221) and is described in "The 2024
MRSI Data Processing and Quantification Challenge Synthetic Dataset" (NMR in
Biomedicine; preprint arXiv:2609.02637).

## Start here

| You want to | Go to |
|---|---|
| look at a dataset | `examples/quickstart.py` |
| read the NIfTI-MRS files in Python or MATLAB | `examples/load_nifti_mrs.py`, `examples/load_nifti_mrs.m` |
| see exactly how the signal of a voxel is built | `examples/forward_model.py` and "Signal model" below |
| fit the data with your own software | `basis_sets/` (LCModel `.BASIS` and NIfTI-MRS) |
| score metabolite maps against the ground truth | `evaluation/evaluate.py` |
| regenerate or modify the data | "Regenerating the data" below, starting with `check_setup.m` |

The first five need only Python and a downloaded dataset:

    pip install -r requirements.txt

## Examples

    cd examples
    python quickstart.py     path/to/TestSub2/TestSub2_all_truth.mat
    python forward_model.py  path/to/Sub5/Sub5_all.mat
    python load_nifti_mrs.py path/to/Sub5/Sub5_mrs_fids_metabolites.nii.gz

`quickstart.py` lists the variables of a `.mat` file and writes a figure with
the anatomical reference, the spectrum of one voxel and its ground-truth
components.

`forward_model.py` rebuilds the metabolite and macromolecular signals of
single voxels from the signal model and compares them with the ground truth.
It reproduces the released signals to numerical precision:

    TestSub2_all_truth.mat: 200 brain voxels
      metabolite signal      relative difference to xtMeta: median 2.9e-16, max 5.4e-16
      macromolecular signal  relative difference to xtMM:   median 4.7e-16, max 1.0e-15
      fitted Gaussian parameter a: 129.8 +/- 5.1 x 1e-4 s^2 (model: 130 +/- 5)

It is the shortest complete statement of the model and a good place to start
when a fit does not behave as expected.

## Things to know before using the data

- **Files.** Every dataset has a MATLAB file (`*_all.mat`, version 7.3, i.e.
  HDF5: use `h5py` in Python, `load` in MATLAB) and the same content as NIfTI
  and NIfTI-MRS files. Testing datasets have a second file `*_all_truth.mat`
  with the ground truth.
- **Variables.** `xtAll` composite data; `xtMeta`, `xtMM`, `xtBaseline`,
  `xtNuisance` the metabolite, macromolecular, baseline, and water + lipid
  signals; `metaMap` the 16 metabolite amplitude maps; `Iref`, `IrefHr` the
  T1-weighted reference; `brainMask`; `B0map` in Hz; `VtMeta`, `VtMM` the
  basis functions; `t` the time axis. `quickstart.py` prints which of them a
  file holds.
- **Frequency axis.** 123.24 MHz, 0 Hz at 4.70 ppm, dwell time 0.83 ms,
  384 points. A resonance at chemical shift d appears at
  (d - 4.70) x 123.24 Hz of `fft(fid)`; no conjugation is needed, for the
  `.mat` and the NIfTI-MRS files alike.
- **Time axis.** The signals start at 1.66 ms, not at 0 (the first two points
  are dropped). The basis functions `VtMeta` and `VtMM` have 386 points and
  start at 0: use their points 3 to 386 with the data.
- **Array order.** A MATLAB array (x, y, z, t) is read by `h5py` as
  (t, z, y, x). The NIfTI arrays are the MATLAB arrays with the first two
  dimensions swapped and the new second dimension and the slice dimension
  reversed.
- **`xtMeta` holds metabolites only.** Macromolecules are a separate signal
  (`xtMM`), which is released for the testing data only.
- **Training data have no baseline.** A baseline signal was added to the
  testing data only.
- **Blind and ground-truth files have different noise.** `xtAll` in
  `TestSubN_all.mat` and in `TestSubN_all_truth.mat` is the same signal with
  two independent noise realizations.
- **Lactate is zero** in all datasets, by design; its basis functions are
  part of the basis set.
- **TestSub5** uses a different in vivo lipid measurement than all other
  datasets, at a lower amplitude.

## Evaluation

`evaluation/evaluate.py` scores a folder of metabolite maps against the ground
truth of a dataset with the two metrics of the challenge, the mean squared
error and the mean absolute error per metabolite:

    python evaluation/evaluate.py <dataset folder or *_all.mat> <submission folder> [--mask brain] [--csv results.csv]

The submission folder holds one NIfTI map per metabolite, named
`*_<metabolite>.nii.gz`, on the 64 x 64 x 32 grid and in the orientation of
the released NIfTI maps.

## Basis sets

`basis_sets/lcmodel/` holds the 16 metabolite functions and the 9
macromolecular components (plus a damped creatine reference) as LCModel
`.BASIS` files, `basis_sets/nifti_mrs/` holds one NIfTI-MRS file per function,
and `basis_functions.tsv` lists names and order. `export_basis.py` writes
them from any released `*_all.mat`; the `.BASIS` files additionally need the
BasiC basis-set converter (`--basic <folder>`).

## Signal model

Constants are given as they appear in the code.

**Grid and timing.** Signals are built on 128 x 128 x 64 (water, lipid) and
64 x 64 x 32 (metabolites, macromolecules) with 386 time points at a dwell
time of 0.83 ms; TR is 450 ms. The high-resolution signals are truncated in
k-space to 64 x 64 x 32 before summation, and the first two time points are
dropped, which leaves 384 points. The voxel size is 2.8 x 3.5 x 4.0 mm.

**Metabolites** (`f_mrsi_sim_meta_all.m`). Sixteen basis functions; the
concentrations and T2 values of gray and white matter are listed at the top of
the function, T1 is 1300 ms for all metabolites. Each voxel signal is weighted
with the gray- and white-matter fractions and the steady-state factor of the
slab excitation profile, and then multiplied with

    exp(i 2 pi B0 t) . exp(-t / T2') . exp(-t^2 / a)

with T2' = (150 - 12.5 |grad B0|) ms, limited to at least 20 ms, where the
gradient is taken in Hz per voxel on the 64 x 64 x 32 grid, and
a = (130 + 5 n) x 10^-4 s^2 with n drawn from a standard normal distribution
for every voxel.

**Macromolecules** (same function). Nine components, T1 = 250 ms, with the
amplitudes below relative to the concentration of the creatine basis function
at 3.9 ppm in the same tissue (6.9 mM in gray matter, 5.5 mM in white matter).
They receive the same lineshape factor as the metabolites and an additional
decay exp(-t / 30 ms).

| Component | Gray matter | White matter |
|---|---|---|
| MM 0.90 | 0.4 x 0.14049 x 0.8 | 0.4 x 0.14225 x 0.8 |
| MM 1.21 | 0.4 x 0.24152 / 1.5 | 0.4 x 0.24152 / 1.5 |
| MM 1.43 | 0.4 x 0.27404 / 1.5 | 0.4 x 0.27404 / 1.5 |
| MM 1.67 | 0.4 x 0.2447 / 1.5 | 0.4 x 0.2447 / 1.5 |
| MM 2.04 | 0.4 x 0.099662 x 3 | 0.4 x 0.042158 x 3 |
| MM 2.26 | 0.4 x 0.045433 x 3 | 0.4 x 0.020042 x 3 |
| MM 2.99 | 0.4 x 0.35101 | 0.4 x 0.39498 |
| MM 3.21 | 0.4 x 0.20234 | 0.4 x 0.22049 |
| MM 3.77 | 0.4 x 0.33077 | 0.4 x 0.33268 |

**Water** (`f_mrsi_sim_water_all.m`). Four compartments (gray matter, white
matter, CSF, soft tissue) with water content 80, 70, 100 and 85 % of 55.2 M,
T2 of 110, 80, 1800 and 60 ms (standard deviation 5 ms, drawn per voxel), and
T1 of 1330, 830, 4500 and 1200 ms, drawn per voxel from the neighbouring
entries of the look-up table (2, 2, 40 and 10 entries to either side). The
residual longitudinal magnetization after WET is read from the look-up table
for the B0 offset, T1 and slab position of the voxel. The same T2' term as
above is applied, on the 128 x 128 x 64 grid. Only the suppressed water signal
is stored.

**Lipid** (`f_mrsi_sim_lipid_all.m`). The lipid signal is a measured in vivo
signal, not a model. The registered lipid reference is rotated with the
subject, set to zero inside the brain, aligned slice by slice to the
soft-tissue map of the subject with a 2D affine registration (`imregtform`,
multimodal), resampled to 128 x 128 x 64 and multiplied with the phase of the
subject's B0 map. In the assembly it is scaled with `lipid_r` x 8 x 10^4.
Two in vivo measurements were used: reference 1 for all training datasets and
seven testing datasets, and reference 2 (a different session, reconstructed to
high spatial resolution with a projection-onto-convex-sets step) for
`TestSub5`, there with `lipid_r` = 1/7. The references were acquired with
informed consent, which includes the public release of the data.

**B0 map.** The field map of the subject is rotated and cut like the
anatomical image and converted to Hz. Its mean over the brain is subtracted
and the offset `df` is added. In the code the brain mask of slices 13 to 52 is
applied to slices 1 to 40 of the map for this mean, so the B0 map is centred
on the lower part of the slab.

**Baseline** (testing data only). Generated outside this code with MRS-Sim as
a bounded, smoothed random walk in the spectral domain, drawn independently
for every voxel inside the brain mask: range 1 to 6 ppm, 50 points per ppm,
step standard deviation 0.05, bounds -1 to 1, smoothing window 0.35 to 0.40,
start and end at 0, scale drawn from 0 to 0.2. The assembly reads it from
`<ID>_all_baselines.mat` and multiplies it with `baseline_r` = 0.3. The
resulting signal is in the ground-truth files (`xtBaseline`).

**Assembly** (`f_mrsi_sim_all.m`). Complex Gaussian noise with standard
deviation `noise_r` x 10^-3 per real and imaginary part is added.

- Training data: metabolites + macromolecules + residual water + lipid + noise.
- Testing data 1: the same, plus the baseline.
- Testing data 2: metabolites + macromolecules + baseline + noise.

**Frequency axis.** `mrsi_sim_meta_basis.m` and `common/meta_mm_basis.mat`
carry `hzpppm = 127.732434` and `ppmoff = 4.65`. These values only select the
frequency window in which the basis functions are normalized and label the
axis; the basis functions themselves were simulated for 123.24 MHz. The
released files carry the correct values, 123.24 and 4.70.

**NIfTI-MRS export.** With (d1, d2, z, t) the dimensions of a MATLAB array,
the NIfTI arrays are (d2, d1, z, t) with d1 and z reversed. In the challenge
release and in version 1 of the Zenodo record, the MRSI files of
`TestSub1` and `TestSub10` were exported with d2 reversed as well
(`save_mrsi_nifti.py --flip_first_axis`), so there
`*_mrs_fids_si_data.nii.gz` of these two datasets is mirrored along the first
NIfTI axis relative to the `.mat` file and to the anatomical NIfTI files.
Version 2 of the record holds the two files without this extra reversal (see
Section 10 of its `README.txt`).

## Datasets and their settings

`subjects.csv` lists, for every released dataset, the HCP subject and the
settings with which it was generated.

| Column | Meaning |
|---|---|
| `release_id` | Name of the dataset in the release (`Sub1` to `Sub24`, `TestSub1` to `TestSub5`, `TestSub10` to `TestSub12`). |
| `hcp_id` | Folder name of the Human Connectome Project (HCP) subject. |
| `partition` | `training`, `testing1` (sub-challenge 1) or `testing2` (sub-challenge 2, no water and no lipid). |
| `rot_angle` | Rotation of the head in degrees before the slab is cut (`imrotate3` about the second array axis). |
| `z_start`, `z_end` | Slice indices on the grid of the T1-weighted image; the slab consists of the 182 slices centred on their midpoint. |
| `df` | Global frequency offset added to the B0 map in Hz. |
| `noise_r` | Noise level relative to the training data. |
| `lipid_r` | Lipid amplitude relative to the training data. |
| `baseline_r` | Scaling of the baseline signal (0: no baseline). |
| `lipid_reference` | Lipid reference measurement that was used (1 or 2). |

Two entries are not taken from the archived scripts but recovered from the
released data. Rotation angle and slice range of `Sub1` to `Sub4`: the
T1-weighted image of the subject was rotated and cut for every angle and slab
position and compared with the reference image of the dataset; the same search
returns the archived values exactly for the subjects for which they are known.
`df = 10` of `TestSub4`: the centring of the B0 map described above gives
0.4 +/- 0.3 Hz for the other 31 datasets and 9.7 Hz for `TestSub4`.

## Repository layout

Each stage of the generation writes files that the next stage reads.

| Stage | Folder | Entry point | What it does |
|---|---|---|---|
| 1. Anatomy | `01_anatomy/` | `prepare.py`, `segmentAll.m` | Unpacks the HCP images and segments the T1-weighted image into six tissue classes with SPM8 ("New Segment"). Stores tissue maps, T1-weighted image and field map per subject in `<ID>_segmentation_output.mat`. |
| 2. RF pulses | `02_rf_pulses/` | `test_SLR.m`, `test_water_WET1.m` | Designs the slab-selective SLR excitation pulse and stores its profile (`common/slr40_8k.mat`). Bloch-simulates the WET water suppression over B0 offset, T1 and slab position and stores the residual longitudinal magnetization as a look-up table (`common/wet1_suppression.mat`). |
| 3. Basis functions | `03_basis/` | `mrsi_sim_meta_basis.m` | Interpolates the metabolite basis functions (`basis_3T/`) and the nine macromolecular components (`macromolecules/`) onto the acquisition raster and stores them in `common/meta_mm_basis.mat`. |
| 4. Lipid reference | `04_lipid_reference/` | scripts in `reference_1/`, `reference_2/` | Extracts the lipid signal from an in vivo FID-EPSI measurement without water and lipid suppression, resamples it in time, interpolates it onto the grid of the T1-weighted image of the same session, and writes one NIfTI volume per time point. |
| 5. Registration | `05_registration/` | `register_donor_to_subject.sh`, `apply_transform.sh` | Registers the T1-weighted image of the lipid measurement to the T1-weighted image of each subject with ANTs (SyN) and applies the transform to every time point of the lipid reference. |
| 6. Synthesis | `06_synthesis/` | `run_synthesis.m` | Builds, per subject, the lipid, water, metabolite and macromolecular signals and assembles the dataset. |
| 7. Export | `07_export/` | `save_mrsi_nifti.py`, `save_nifti_mrs.py` | Writes the NIfTI-MRS and NIfTI files of the release from the `.mat` file. |

Other folders: `common/` (small intermediate files of stages 2 and 3),
`examples/`, `evaluation/`, `basis_sets/`, and `util/` (FFT and resampling
helpers, Bloch simulation, and `dicm2nii/nii_tool.m` by Xiangrui Li under its
own licence). `03_basis/literature_values/` holds the literature tables from
which the metabolite concentrations and relaxation times were chosen.

## Regenerating the data

Run `check_setup.m` in MATLAB first. It lists which input files, toolboxes and
subjects are in place and where each missing item comes from.

Requirements: MATLAB (developed with R2023, also run with R2025a) with the
Image Processing Toolbox and the Parallel Computing Toolbox; SPM8 (revision
4667 was used) in `util/spm8/` and the NIfTI toolbox (`load_nii`, `make_ana`)
for stage 1; ANTs for stage 5; Python with `nifti-mrs` for stage 7; and the
structural 3 T data of the HCP (S1200 release), obtained from the HCP under
its data use terms.

SPM8 has no compiled files for MATLAB on Apple Silicon. There, its MEX files
have to be compiled from `src/` and `toolbox/DARTEL/` with
`mex -compatibleArrayDims` (the DARTEL files also with
`CFLAGS='$CFLAGS -std=gnu89'`), and `MACA64` has to be added to the list of
platforms in `spm_platform.m`.

Data layout (`setPath.m` defines the folders):

    data/<ID>_3T/                          one folder per HCP subject
        scans/103_T1w/NIFTI/<ID>_3T_T1w_MPR1.nii.gz
        <ID>_3T_segmentation_output.mat    written by stage 1
        MEMPR2T1w_*                        written by stage 5
        lipid_registered/                  written by stage 5
        <ID>_3T_all_baselines.mat          testing datasets only
    common/
        slr40_8k.mat, meta_mm_basis.mat    in this repository
        wet1_suppression.mat               from Zenodo
        MEMPR_iso1mm_RMS.nii.gz            from Zenodo (T1-weighted image, lipid reference 1, defaced)
        lipid_ref/                         from Zenodo (lipid reference 1, unpack lipid_ref.tar)
        MEMPRAGE_RMS.nii.gz                from Zenodo (T1-weighted image, lipid reference 2, defaced; TestSub5 only)
        lipid_ref_new/                     from Zenodo (lipid reference 2, unpack lipid_ref_new.tar; TestSub5 only)
    util/spm8/                             SPM8, not included

1. Place each HCP subject of `subjects.csv` in `data/<ID>_3T/` and the Zenodo
   files in `common/`.
2. Run `01_anatomy/prepare.py` and `01_anatomy/segmentAll.m`.
3. Run, from `05_registration/`,

       ./register_donor_to_subject.sh ../data ../common/MEMPR_iso1mm_RMS.nii.gz <ID>_3T ...
       ./apply_transform.sh ../data ../common/lipid_ref <ID>_3T ...

   For `TestSub5` (872764_3T), use `../common/MEMPRAGE_RMS.nii.gz` and
   `../common/lipid_ref_new` instead.

4. Run `06_synthesis/run_synthesis.m`. Each subject folder then holds
   `<ID>_lipid.mat`, `<ID>_water.mat`, `<ID>_meta_mm.mat` and `<ID>_all.mat`
   (testing datasets also `<ID>_all_truth.mat`).
5. Run the scripts in `07_export/` on the `.mat` file.

Stages 2 to 4 only need to be rerun if the pulses, the basis functions or the
lipid reference are changed; their outputs are in `common/` or on Zenodo.

A regenerated dataset is not identical to the released one in its lipid
signal. The random draws (noise, the relaxation-time perturbations of the
water model and the Gaussian lineshape parameter) come from MATLAB's default
random stream and are reproduced when `run_synthesis.m` is run for one subject
in a new MATLAB session: for `Sub5`, the metabolite, macromolecular, water and
noise signals, the field map and the masks were identical to the released data
to numerical precision (relative difference about 1e-14). The lipid signal
depends on the registration of stage 5, which is not repeatable bit for bit
(ANTs is run without a fixed random seed, and its version may differ). For
`Sub5`, the regenerated lipid signal had the same distribution as the released
one (correlation of the magnitude images 0.99, total signal 0.99, correlation
of the summed spectra 0.9997) but differed by 20 to 25 % voxel by voxel. In
addition, the T1-weighted image of the lipid measurement on Zenodo is defaced,
whereas the original registration used it before defacing.

### What cannot be regenerated from this repository

- The baselines of the testing data: the MRS-Sim call is not part of this
  code (parameters under "Signal model"). The baseline signals themselves are
  in the ground-truth files.
- The pulse design of stage 2 (`test_SLR.m`) needs the functions `rfslr` (SLR
  design) and `rab` (composition of two rotations given by their Cayley-Klein
  parameters), and stage 4 needs the raw in vivo data and the functions
  `nsRm3D`, `mpocs3d` and `gen_osz_coords`. These scripts are included as
  documentation of how the files in `common/` and on Zenodo were made. The
  second script of stage 2, `test_water_WET1.m`, runs with the stored pulse
  profile `common/slr40_8k.mat`.

### What was checked

The scripts are the ones that were used, cleaned for release: one shared path
setup, one table of settings, and the per-partition copies of the synthesis
functions merged. The following was verified after the clean-up, with MATLAB
R2025a, SPM8 revision 4667 and ANTs 2.6.5:

- stage 1, run for one HCP subject (100610) and compared with the original
  segmentation output: T1-weighted image and field maps identical, tissue
  class different in 7 of 26 million voxels (SPM8 compiled anew);
- stage 2: `test_water_WET1.m` regenerates `wet1_suppression.mat` exactly;
- stage 3 regenerates `common/meta_mm_basis.mat` (differences below 1e-13);
- stages 5 and 6, run for `Sub5` and compared with the released data: all
  signals except the lipid signal identical to numerical precision (see
  "Regenerating the data");
- the assembly function gives the expected sum, noise level and output
  variables for all three partitions on small synthetic inputs;
- stage 7: `save_mrsi_nifti.py` reproduces the released NIfTI-MRS data, and
  `save_nifti_mrs.py` the released anatomical image, field map, brain mask
  and 16 metabolite maps;
- `basis_sets/export_basis.py` reproduces the released basis functions;
- the metabolite and macromolecular model reproduces the released signals to
  numerical precision (`examples/forward_model.py`);
- the evaluation script returns zero error for the ground truth scored
  against itself;
- substeps 5 and 9 of the derivation of the macromolecular components
  reproduce the stored linewidths and ratios.

Not rerun: `test_SLR.m` of stage 2 and stage 4 (functions and data listed
above), and stage 6 for a testing dataset with its baseline input file, which
is not part of this code.

## Derivation of the macromolecular components

`03_basis/macromolecules/` holds the nine macromolecular components and the
damped creatine reference as NIfTI files; these are the inputs of stage 3.
`03_basis/macromolecules/derivation/` documents how they were obtained, a step
that precedes the simulation (see `Notes.txt` there for the list of substeps):

| Substep | Script | What it does |
|---|---|---|
| 5 | `SubStep5_.../CalcFHWMOfMMBasisComponents.m` | Linewidths of the macromolecular basis components. |
| 6 | `SubStep6_.../ConvertjMRUITextFilesToSpecNifti_v1.m` | Converts the components from jMRUI text files to `.mat` and NIfTI. |
| 7 | `SubStep7_.../ConvertMMBasisSetFrom7Tto3T.m`, `CalcInVivoFHWMOfMMsAt3T.m` | Converts the 7 T components to 3 T and measures the in vivo linewidths at 3 T. |
| 9 | `SubStep9_.../GetMMDependencyOnGMWM_v3.m` | Derives the gray- and white-matter ratios of each component from fitted volunteer data. |

`dep/` holds the helper functions these scripts call, and `DataAndResults/` the
small result files. The scripts are included as they were used, for
documentation. Substeps 1 to 4 and 8 have no code here, and the larger inputs
(the jMRUI text files, the LCModel basis sets, and the in vivo data) are not
included, so substeps 6 and 7 cannot be rerun from this repository. The fitted
volunteer maps that substep 9 reads are in `DataAndResults/MMData_v2.mat`.

## Licence

BSD 2-Clause, see the `LICENSE` file of the repository. Exceptions:
`util/dicm2nii/` keeps its own licence file,
`05_registration/ANTsRegistrationSyN.sh` is part of ANTs, and
`07_export/save_mrsi_nifti.py` contains two functions from spec2nii, each
under the licence of its project. The dataset itself is distributed under the
terms stated in its Zenodo record.
