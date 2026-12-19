"""Score metabolite maps against the ground truth of the 2024 MRSI Challenge dataset.

For every metabolite, the mean squared error (MSE) and the mean absolute error
(MAE) between the submitted and the ground-truth amplitude map are computed,
as in the challenge. By default all voxels of the volume are used; with
--mask brain, only voxels inside the released brain mask are used.

Ground truth, one of
    a dataset folder of the release with the NIfTI maps
        <ID>_mrs_metab_result_<metabolite>.nii.gz  (and <ID>_mri_brain_mask.nii.gz)
    a released  <ID>_all.mat  or  <ID>_all_truth.mat  file (variables metaMap, brainMask)

Submission
    a folder with one NIfTI map per metabolite, named *_<metabolite>.nii.gz
    (metabolite names in lowercase, as in the release), on the 64 x 64 x 32 grid
    and in the orientation of the released NIfTI maps.

A metabolite that is missing from the submission is scored against a map of
zeros and marked in the output.

Usage:
    python evaluate.py <ground_truth> <submission_folder> [--mask none|brain] [--csv results.csv]

Requires numpy and nibabel; h5py only if the ground truth is a .mat file.
"""
import argparse
import csv
import glob
import os
import sys

import numpy as np

METABOLITES = ("Asp", "GABA", "Gln", "Glu", "Lac", "Lac41", "NAA", "NAAG",
               "PE", "PE40", "Tau", "mIns", "sIno", "tCho", "tCr", "tCr39")


def load_nifti(path):
    import nibabel as nib

    return np.asarray(nib.load(path).dataobj, dtype=float)


def mat_to_nifti_layout(vol):
    """A map stored as (z, dim2, dim1) in the HDF5 .mat file, reordered to the
    (i, j, z) layout of the released NIfTI maps: nifti[i, j, z] = mat[n_z-1-z, i, n_2-1-j]."""
    return np.transpose(vol[::-1, :, ::-1], (1, 2, 0))


def find_map(folder, name):
    """The file in a folder whose name ends in _<name>.nii or _<name>.nii.gz (case-insensitive)."""
    hits = [p for p in glob.glob(os.path.join(folder, "*.nii*"))
            if os.path.basename(p).lower().split(".nii")[0].endswith("_" + name.lower())]
    if len(hits) > 1:
        raise ValueError(f"more than one map for {name} in {folder}: {hits}")
    return hits[0] if hits else None


def load_truth(path):
    """Returns ({name: map}, brain mask or None), all in NIfTI layout."""
    if os.path.isdir(path):
        maps = {}
        for name in METABOLITES:
            f = find_map(path, "result_" + name)
            if f is None:
                raise FileNotFoundError(f"no ground-truth map for {name} in {path}")
            maps[name] = load_nifti(f)
        m = find_map(path, "brain_mask")
        return maps, (load_nifti(m) > 0 if m else None)
    import h5py

    with h5py.File(path, "r") as f:
        meta = f["metaMap"][:]
        mask = f["brainMask"][:] > 0
    return ({name: mat_to_nifti_layout(meta[i]) for i, name in enumerate(METABOLITES)},
            mat_to_nifti_layout(mask))


def score(truth, submission_folder, mask=None):
    rows = []
    for name in METABOLITES:
        t = truth[name]
        f = find_map(submission_folder, name)
        est = load_nifti(f) if f else np.zeros_like(t)
        if est.shape != t.shape:
            raise ValueError(f"{name}: submitted map has shape {est.shape}, expected {t.shape}")
        d = est - t
        if mask is not None:
            d = d[mask]
        rows.append({"metabolite": name, "mse": float(np.mean(d ** 2)), "mae": float(np.mean(np.abs(d))),
                     "missing": f is None})
    return rows


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("ground_truth")
    ap.add_argument("submission")
    ap.add_argument("--mask", choices=("none", "brain"), default="none")
    ap.add_argument("--csv", default=None)
    a = ap.parse_args(argv)

    truth, brain = load_truth(a.ground_truth)
    if a.mask == "brain" and brain is None:
        sys.exit("no brain mask found next to the ground truth")
    rows = score(truth, a.submission, brain if a.mask == "brain" else None)

    print(f"{'metabolite':10s} {'MSE':>12s} {'MAE':>12s}")
    for r in rows:
        print(f"{r['metabolite']:10s} {r['mse']:12.4e} {r['mae']:12.4e}{'   (missing, scored as zero)' if r['missing'] else ''}")
    print(f"{'mean':10s} {np.mean([r['mse'] for r in rows]):12.4e} {np.mean([r['mae'] for r in rows]):12.4e}")
    if a.csv:
        with open(a.csv, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=["metabolite", "mse", "mae", "missing"])
            w.writeheader()
            w.writerows(rows)
    return rows


if __name__ == "__main__":
    main()
