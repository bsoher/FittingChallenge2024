"""Rebuild the metabolite and macromolecular signals of single voxels from
the signal model, and compare them with the released ground truth.

This is the forward model of 06_synthesis/f_mrsi_sim_meta_all.m written out
for one voxel. It needs only a released file with ground truth and
common/slr40_8k.mat of this repository:

    python forward_model.py path/to/Sub5_all.mat
    python forward_model.py path/to/TestSub2_all_truth.mat --voxels 500

Training files contain the metabolite signal only; the ground-truth files of
the testing data contain the macromolecular signal as well.

Model of one voxel, with t the released time axis (starts at 1.66 ms):

    metabolites     s_M(t) = L(t) * sum_n phi_n(t) * (u c_n^GM exp(-t/T2_n^GM) + v c_n^WM exp(-t/T2_n^WM))
    macromolecules  s_B(t) = L(t) * exp(-t / 30 ms) * R(z) * sum_m psi_m(t) * (u b_m^GM + v b_m^WM)
    lineshape       L(t)   = exp(i 2 pi B0 t) * exp(-t / T2') * exp(-t^2 / a)

    u, v    gray- and white-matter fraction of the voxel times the steady-state
            weight W(z) of the slab excitation for T1 = 1300 ms. The tissue
            maps are not part of the release; u and v are obtained here from
            the 16 released metabolite amplitude maps, metaMap_n = u c_n^GM + v c_n^WM.
    T2'     (150 - 12.5 |grad B0|) ms, at least 20 ms; gradient in Hz per voxel
    a       (130 + 5 n) * 1e-4 s^2 with n drawn per voxel from a standard normal
            distribution. The draws were not stored, so a is fitted here: it is
            the only free parameter per voxel.
    R(z)    ratio of the steady-state weights for T1 = 250 ms and 1300 ms

Needs numpy, scipy and h5py.
"""
import argparse
import os

import h5py
import numpy as np
from scipy.io import loadmat

from mrsi_io import read

# metabolites, in the order of VtMeta:
# Asp GABA Gln Glu Lac Lac41 NAA NAAG PE PE40 Tau mIns sIno tCho tCr tCr39
C_GM = np.array([3.70, 1.86, 3.90, 8.60, 0, 0, 10.98, 1.40, 2.12, 2.12, 1.93, 4.30, 0.50, 1.38, 6.90, 6.90]) * 1e-3
C_WM = np.array([2.07, 0.88, 2.20, 6.00, 0, 0, 7.49, 2.60, 2.12, 2.12, 1.74, 3.10, 0.57, 1.78, 5.50, 5.50]) * 1e-3
T2_GM = np.array([200, 200, 200, 200, 200, 200, 261, 261, 200, 200, 200, 200, 200, 235, 160, 160]) * 1e-3
T2_WM = np.array([200, 200, 200, 200, 200, 200, 351, 351, 200, 200, 200, 200, 200, 239, 177, 177]) * 1e-3
# macromolecules, in the order of VtMM (0.90 1.21 1.43 1.67 2.04 2.26 2.99 3.21 3.77 ppm),
# relative to the concentration of tCr39 in the same tissue
B_GM = 0.4 * np.array([0.14049 * 0.8, 0.24152 / 1.5, 0.27404 / 1.5, 0.2447 / 1.5, 0.099662 * 3, 0.045433 * 3,
                       0.35101, 0.20234, 0.33077]) * C_GM[15]
B_WM = 0.4 * np.array([0.14225 * 0.8, 0.24152 / 1.5, 0.27404 / 1.5, 0.2447 / 1.5, 0.042158 * 3, 0.020042 * 3,
                       0.39498, 0.22049, 0.33268]) * C_WM[15]
TR, T1_META, T1_MM = 0.450, 1.300, 0.250


def slab_weight(slr_file, n_slices, t1):
    """Steady-state signal weight of every slice for the SLR slab excitation."""
    slr = loadmat(slr_file)
    z, a, b = slr['z'].ravel(), slr['aZ'].ravel(), slr['bZ'].ravel()
    zz = np.linspace(-6.4, 6.4, n_slices)
    a = np.interp(zz, z, a.real) + 1j * np.interp(zz, z, a.imag)
    b = np.interp(zz, z, b.real) + 1j * np.interp(zz, z, b.imag)
    cos_theta = 1 - 2 * np.abs(b) ** 2
    sin_theta = (2 * np.conj(a) * b).real
    e1 = np.exp(-TR / t1)
    # the slice order of the released arrays is reversed relative to the simulation
    return ((1 - e1) / (1 - cos_theta * e1) * sin_theta)[::-1]


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    parser = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    parser.add_argument('mat_file', help='released *_all.mat (training) or *_all_truth.mat (testing)')
    parser.add_argument('--voxels', type=int, default=200, help='number of brain voxels to check (default 200)')
    parser.add_argument('--slr', default=os.path.join(here, '..', 'common', 'slr40_8k.mat'))
    args = parser.parse_args()

    with h5py.File(args.mat_file, 'r') as f:
        if 'xtMeta' not in f:
            raise SystemExit('This file holds no ground truth. Use a training file or a *_all_truth.mat file.')
        t = read(f, 't').ravel()
        phi = read(f, 'VtMeta')[-len(t):]            # (t, 16); the release drops the first two time points
        psi = read(f, 'VtMM')[-len(t):, :9]          # (t, 9); column 10 is the damped creatine reference
        mask = read(f, 'brainMask') > 0              # (z, y, x)
        b0 = read(f, 'B0map')
        meta_map = read(f, 'metaMap')                # (16, z, y, x)
        has_mm = 'xtMM' in f

        grad = np.gradient(b0)
        t2p = np.maximum((150 - 12.5 * np.sqrt(sum(g ** 2 for g in grad))) * 1e-3, 20e-3)
        ratio_mm = slab_weight(args.slr, b0.shape[0], T1_MM) / slab_weight(args.slr, b0.shape[0], T1_META)

        candidates = np.argwhere(mask & (meta_map[6] > 0.3 * meta_map[6].max()))
        rng = np.random.default_rng(0)
        voxels = candidates[rng.choice(len(candidates), min(args.voxels, len(candidates)), replace=False)]

        conc = np.stack([C_GM, C_WM], axis=1)
        nonzero = C_GM > 0
        res_meta, res_mm, a_fit = [], [], []
        for z, y, x in voxels:
            u, v = np.linalg.lstsq(conc[nonzero], meta_map[nonzero, z, y, x], rcond=None)[0]

            s_meta = (phi * (u * C_GM * np.exp(-t[:, None] / T2_GM) + v * C_WM * np.exp(-t[:, None] / T2_WM))).sum(1)
            s_meta = s_meta * np.exp(2j * np.pi * b0[z, y, x] * t - t / t2p[z, y, x])

            x_meta = read(f, 'xtMeta', np.s_[:, z, y, x])
            # Gaussian parameter: -log|x / s| = t^2 / a, weighted least squares
            w = np.abs(s_meta) ** 2
            ok = np.abs(s_meta) > 0.05 * np.abs(s_meta).max()
            inv_a = np.sum(w[ok] * t[ok] ** 2 * -np.log(np.abs(x_meta[ok] / s_meta[ok]))) / np.sum(w[ok] * t[ok] ** 4)
            gauss = np.exp(-t ** 2 * inv_a)
            a_fit.append(1 / inv_a)
            res_meta.append(np.linalg.norm(x_meta - s_meta * gauss) / np.linalg.norm(x_meta))

            if has_mm:
                s_mm = (psi * (ratio_mm[z] * (u * B_GM + v * B_WM))).sum(1)
                s_mm = s_mm * np.exp(2j * np.pi * b0[z, y, x] * t - t / t2p[z, y, x]) * gauss * np.exp(-t / 30e-3)
                x_mm = read(f, 'xtMM', np.s_[:, z, y, x])
                res_mm.append(np.linalg.norm(x_mm - s_mm) / np.linalg.norm(x_mm))

    print(f'{os.path.basename(args.mat_file)}: {len(voxels)} brain voxels')
    print(f'  metabolite signal      relative difference to xtMeta: median {np.median(res_meta):.1e}, max {np.max(res_meta):.1e}')
    if has_mm:
        print(f'  macromolecular signal  relative difference to xtMM:   median {np.median(res_mm):.1e}, max {np.max(res_mm):.1e}')
    else:
        print('  macromolecular signal  not in this file (only in the *_all_truth.mat files of the testing data)')
    print(f'  fitted Gaussian parameter a: {np.mean(a_fit) * 1e4:.1f} +/- {np.std(a_fit) * 1e4:.1f} x 1e-4 s^2 (model: 130 +/- 5)')


if __name__ == '__main__':
    main()
