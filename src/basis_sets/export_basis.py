"""Export the released basis functions as LCModel .BASIS and NIfTI-MRS files.

Input: any released ``*_all.mat``; the arrays VtMeta (386 x 16) and VtMM
(386 x 10) are identical in all of them. The basis functions start at t = 0,
two samples before the first sample of the released data, have a dwell time of
0.83 ms and a transmitter frequency of 123.24 MHz, with 0 Hz at 4.70 ppm.

Output, in <out_dir>:
    lcmodel/mrsi_challenge_metabolites.BASIS      16 metabolite functions
    lcmodel/mrsi_challenge_macromolecules.BASIS   9 MM components + tCr reference
    nifti_mrs/metab_<name>.nii.gz, mm_<name>.nii.gz   one NIfTI-MRS file each
    basis_functions.tsv                           names, file names, order

Conventions:
  * The .BASIS files are written with the BasiC converter in LCModel's own
    layout (frequency domain, zero-filled to 772 points, centre at 4.65 ppm).
    Checked with LCModel itself: a synthetic spectrum built from the 16
    functions is fitted with zero frequency shift and the correct
    concentration ratios.
  * The NIfTI-MRS files store the time-domain samples exactly as in the .mat
    files, without conjugation and with 0 Hz at 4.70 ppm, like the NIfTI-MRS
    data files of the release. Basis and data can therefore be combined
    without any further conversion.

Usage:
    python export_basis.py <path/to/SubX_all.mat> <out_dir> [--basic <BasiC folder>]

The NIfTI-MRS files and the table are always written. The .BASIS files are
written only if --basic gives the folder of the BasiC basis-set converter.
Needs numpy, h5py and nibabel.
"""
import argparse
import json
import os
import sys
from datetime import datetime, timezone

import h5py
import nibabel as nib
import numpy as np

DWELL = 0.83e-3
MHZ = 123.24
PPM_CENTRE = 4.70
METAB = ["Asp", "GABA", "Gln", "Glu", "Lac", "Lac41", "NAA", "NAAG",
         "PE", "PE40", "Tau", "mIns", "sIno", "tCho", "tCr", "tCr39"]
MM = ["MM09", "MM121", "MM143", "MM167", "MM204", "MM226", "MM299", "MM321", "MM377", "tCrRef"]


def cplx(a):
    return a["real"] + 1j * a["imag"]


def write_basis(path, names, fids, description, basic_dir):
    """LCModel .BASIS via the BasiC basis-set converter (basis_converter).

    BasiC writes the file as LCModel's MakeBasis does: each function as the
    FFT of the conjugated FID, zero-filled to twice its length, referenced to
    LCModel's centre of 4.65 ppm. The released functions have 0 Hz at
    4.70 ppm; BasiC shifts them by the difference, so peaks keep their ppm.
    fids: (n_points, n_functions) complex, time domain, first sample at t = 0.
    """
    basic_dir = os.path.expanduser(basic_dir)
    for folder in (os.path.join(basic_dir, "basis_converter"), basic_dir):
        if folder not in sys.path:
            sys.path.insert(0, folder)
    from basis_converter.writers.write_lcmodel import write_lcmodel_basis

    cores = [dict(fid=fids[:, i], sw=1.0 / DWELL, sf=MHZ, n=fids.shape[0], name=name, centerFreq=PPM_CENTRE)
             for i, name in enumerate(names)]
    write_lcmodel_basis(cores, path, te=0.0, seq="fid", description=description)


def write_nifti_mrs(path, fid, name):
    data = np.asarray(fid, np.complex128).reshape(1, 1, 1, -1)
    img = nib.Nifti2Image(data, np.diag([10000.0, 10000.0, 10000.0, 1.0]))
    h = img.header
    h["pixdim"][4] = DWELL
    h.set_xyzt_units("mm", "sec")
    h["intent_name"] = b"mrs_v0_9"
    h.set_qform(None, code=0)
    h.set_sform(None, code=0)
    meta = {
        "SpectrometerFrequency": [MHZ],
        "ResonantNucleus": ["1H"],
        "EchoTime": 0.0,
        "ConversionMethod": "export_basis.py, 2024 MRSI Challenge synthetic dataset",
        "ConversionTime": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "BasisFunction": {"Value": name,
                          "Description": "Name of the simulated basis function stored in this file."},
        "TimeOrigin": {"Value": 0.0,
                       "Description": "Time of the first sample in seconds. The released data start at 1.66 ms, "
                                      "i.e. at sample 3 of this basis function."},
        "ReferencePPM": {"Value": PPM_CENTRE,
                         "Description": "Chemical shift at 0 Hz."},
    }
    h.extensions.append(nib.nifti1.Nifti1Extension(44, json.dumps(meta).encode("utf-8")))
    nib.save(img, path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("mat")
    ap.add_argument("out")
    ap.add_argument("--basic", default=None,
                    help="folder of the BasiC converter; without it, no LCModel .BASIS files are written")
    a = ap.parse_args()
    with h5py.File(a.mat, "r") as f:
        metab, mm = cplx(f["VtMeta"][:]), cplx(f["VtMM"][:])
    assert metab.shape == (386, len(METAB)) and mm.shape == (386, len(MM)), (metab.shape, mm.shape)

    os.makedirs(os.path.join(a.out, "nifti_mrs"), exist_ok=True)
    if a.basic:
        os.makedirs(os.path.join(a.out, "lcmodel"), exist_ok=True)
        write_basis(os.path.join(a.out, "lcmodel", "mrsi_challenge_metabolites.BASIS"), METAB, metab,
                    "2024 MRSI Challenge, 16 metabolite basis functions, 3T FID, t0=0", a.basic)
        write_basis(os.path.join(a.out, "lcmodel", "mrsi_challenge_macromolecules.BASIS"), MM, mm,
                    "2024 MRSI Challenge, 9 MM components + tCr reference, 3T, t0=0", a.basic)
    rows = ["group\tindex\tname\tnifti_mrs_file\tbasis_file"]
    for group, names, arr, bfile in (("metabolite", METAB, metab, "mrsi_challenge_metabolites.BASIS"),
                                     ("macromolecule", MM, mm, "mrsi_challenge_macromolecules.BASIS")):
        prefix = "metab" if group == "metabolite" else "mm"
        for i, name in enumerate(names):
            fn = f"{prefix}_{name}.nii.gz"
            write_nifti_mrs(os.path.join(a.out, "nifti_mrs", fn), arr[:, i], name)
            rows.append(f"{group}\t{i + 1}\t{name}\t{fn}\t{bfile}")
    with open(os.path.join(a.out, "basis_functions.tsv"), "w") as f:
        f.write("\n".join(rows) + "\n")
    print(f"wrote {len(METAB)} + {len(MM)} basis functions to {a.out}"
          + ("" if a.basic else " (NIfTI-MRS only; give --basic for the LCModel .BASIS files)"))


if __name__ == "__main__":
    main()
