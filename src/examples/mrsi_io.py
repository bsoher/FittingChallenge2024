"""Small helpers shared by the examples: reading a released .mat file and
building the ppm axis. Needs numpy and h5py only."""
import h5py
import numpy as np

HZ_PER_PPM = 123.24   # transmitter frequency of the simulation in MHz
PPM_CENTRE = 4.70     # chemical shift at 0 Hz


def read(f, name, index=None):
    """Read one variable of a released .mat file (MATLAB v7.3 = HDF5).

    MATLAB stores arrays column-major, so the HDF5 dimensions are reversed:
    a MATLAB array (x, y, z, t) is read here as (t, z, y, x), and the basis
    matrices VtMeta (16 x 386) and VtMM (10 x 386) as (386, 16) and (386, 10),
    one basis function per column. Complex arrays are stored as real/imag pairs.
    `index` selects part of the array without loading all of it.
    """
    a = f[name][()] if index is None else f[name][index]
    if a.dtype.names:
        a = a['real'] + 1j * a['imag']
    return a


def ppm_axis(n, dwell):
    """ppm value of every point of numpy.fft.fftshift(numpy.fft.fft(fid))."""
    freq = np.fft.fftshift(np.fft.fftfreq(n, dwell))
    return PPM_CENTRE + freq / HZ_PER_PPM


def spectrum(fid, dwell=None, t0=0.0):
    """Spectrum of an FID (last axis = time) on the axis returned by ppm_axis.

    The released signals start at t0 = t[0] = 1.66 ms, not at 0, which puts a
    linear phase on the spectrum. Passing dwell and t0 removes that phase, so
    that narrow lines appear in absorption mode.
    """
    spec = np.fft.fftshift(np.fft.fft(fid, axis=-1), axes=-1)
    if dwell is not None and t0:
        freq = np.fft.fftshift(np.fft.fftfreq(fid.shape[-1], dwell))
        spec = spec * np.exp(-2j * np.pi * freq * t0)
    return spec
