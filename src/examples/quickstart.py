"""First look at a dataset of the 2024 MRSI Challenge.

Lists the variables of a released .mat file, and plots the anatomical
reference with the brain mask and the spectrum of one voxel, together with
its ground-truth components where the file contains them.

    python quickstart.py path/to/Sub5_all.mat
    python quickstart.py path/to/TestSub2_all_truth.mat --voxel 30 28 16 --out voxel.png

The voxel is given as (x, y, z) in MATLAB order, counted from 0. Without
--voxel, the voxel with the largest NAA amplitude in the central slice
is used, among voxels well inside the brain with a B0 offset below 5 Hz
(brightest voxel of the reference image if the file has no ground truth).

Needs numpy, h5py and matplotlib.
"""
import argparse

import h5py
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np

from mrsi_io import ppm_axis, read, spectrum

DESCRIPTION = {
    'xtAll': 'composite MRSI data',
    'xtMeta': 'metabolite signal (ground truth)',
    'xtMM': 'macromolecular signal (ground truth)',
    'xtBaseline': 'baseline signal (ground truth)',
    'xtNuisance': 'residual water + lipid signal (ground truth)',
    'metaMap': 'metabolite amplitude maps (ground truth)',
    'Iref': 'T1-weighted reference on the MRSI grid',
    'IrefHr': 'T1-weighted reference, 128 x 128 x 64',
    'brainMask': 'brain mask',
    'B0map': 'field map in Hz',
    'VtMeta': '16 metabolite basis functions',
    'VtMM': '9 macromolecular basis functions + damped creatine reference',
    't': 'time axis in s',
    'hzpppm': 'transmitter frequency in MHz',
    'ppmoff': 'chemical shift at 0 Hz',
}


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[1])
    parser.add_argument('mat_file')
    parser.add_argument('--voxel', type=int, nargs=3, metavar=('X', 'Y', 'Z'))
    parser.add_argument('--out', default='quickstart.png')
    args = parser.parse_args()

    with h5py.File(args.mat_file, 'r') as f:
        print('Variables (dimensions in MATLAB order):')
        for name in sorted(k for k in f.keys() if not k.startswith('#')):
            print(f'  {name:11s} {str(f[name].shape[::-1]):20s} {DESCRIPTION.get(name, "")}')

        t = read(f, 't').ravel()
        mask = read(f, 'brainMask') > 0          # (z, y, x)
        iref = read(f, 'Iref')
        if args.voxel:
            x, y, z = args.voxel
        else:
            # well inside the brain (mask eroded by 5 voxels), small B0 offset
            z = mask.shape[0] // 2
            inner = mask[z].copy()
            for _ in range(5):
                inner[1:-1, 1:-1] &= inner[:-2, 1:-1] & inner[2:, 1:-1] & inner[1:-1, :-2] & inner[1:-1, 2:]
            inner &= np.abs(read(f, 'B0map', np.s_[z])) < 5
            score = read(f, 'metaMap', np.s_[6, z]) if 'metaMap' in f else read(f, 'Iref', np.s_[z])
            y, x = np.unravel_index(np.argmax(np.where(inner, score, -np.inf)), inner.shape)
        print(f'Voxel (x, y, z) = ({x}, {y}, {z}), B0 offset {read(f, "B0map", np.s_[z, y, x]):.1f} Hz')

        fids = {name: read(f, name, np.s_[:, z, y, x])
                for name in ('xtAll', 'xtNuisance', 'xtMeta', 'xtMM', 'xtBaseline') if name in f}

    dwell = t[1] - t[0]
    ppm = ppm_axis(len(t), dwell)

    def spec(fid):
        return spectrum(fid, dwell, t[0]).real

    fig, ax = plt.subplots(1, 3, figsize=(15, 4.2))

    ax[0].imshow(iref[z], cmap='gray', origin='lower')
    ax[0].contour(mask[z], [0.5], colors='m', linewidths=0.8)
    ax[0].plot(x, y, 'r+', ms=12, mew=2)
    ax[0].set_title(f'T1-weighted reference, slice z = {z}')
    ax[0].axis('off')

    ax[1].plot(ppm, spec(fids['xtAll']), 'k', lw=0.8)
    ax[1].set_xlim(ppm.max(), ppm.min())
    ax[1].set_title('Composite data (xtAll), full range')
    ax[1].set_xlabel('ppm')

    sel = (ppm > 0.2) & (ppm < 4.3)
    if 'xtNuisance' in fids:
        ax[2].plot(ppm[sel], spec(fids['xtAll'] - fids['xtNuisance'])[sel], color='0.6', lw=0.8,
                   label='xtAll - xtNuisance')
    elif len(fids) == 1:
        ax[2].plot(ppm[sel], spec(fids['xtAll'])[sel], color='0.6', lw=0.8, label='xtAll')
    for name, colour in (('xtMeta', 'C0'), ('xtMM', 'C1'), ('xtBaseline', 'C2')):
        if name in fids:
            ax[2].plot(ppm[sel], spec(fids[name])[sel], colour, lw=1.0, label=name)
    ax[2].set_xlim(4.3, 0.2)
    ax[2].set_title('Metabolite range')
    ax[2].set_xlabel('ppm')
    ax[2].legend(frameon=False, fontsize=8)

    fig.tight_layout()
    fig.savefig(args.out, dpi=130)
    print('Figure written to', args.out)


if __name__ == '__main__':
    main()
