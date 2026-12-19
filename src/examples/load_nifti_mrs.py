'''
load_nifti_mrs.py
Ing. John T LaMaster, 2024; revised for the code release (complex data,
frequency axis of the released files).

DESCRIPTION:
Loads a NIfTI-MRS file of the 2024 MRSI Challenge dataset and returns the
complex data array (x, y, z, t) and the NIfTI-MRS header extension.

    data, header = load_nifti_mrs('TestSub2_mrs_fids_si_data.nii.gz')
    data, header = load_nifti_mrs('Sub5_mrs_fids_metabolites.nii.gz', display=True)

    python load_nifti_mrs.py path/to/file.nii.gz        # plots the centre voxel

With display=True the spectrum of one voxel is plotted (centre voxel unless
voxel=(x, y, z) is given).

Conventions of the released files: transmitter frequency 123.24 MHz, 0 Hz at
4.70 ppm, dwell time 0.83 ms, first sample at 1.66 ms. A resonance at
chemical shift d appears at the frequency (d - 4.70) * 123.24 Hz of
numpy.fft.fft(fid). The NIfTI array is the MATLAB array of the .mat file with
its first two dimensions swapped and the new second dimension and the slice
dimension reversed.

DEPENDENCIES:
nibabel, numpy; matplotlib for the display.

ONLINE DOCS for NIFTI-MRS:
Specification - https://github.com/wtclarke/mrs_nifti_standard/blob/master/specification.MD
'''
import json

import nibabel as nib
import numpy as np

__all__ = ['load_nifti_mrs']

PPM_CENTRE = 4.70      # chemical shift at 0 Hz
FIRST_SAMPLE = 1.66e-3  # time of the first sample in s


def load_nifti_mrs(fname, display=False, voxel=None):
    # Load the NIfTI-MRS file; the data are complex
    nii = nib.load(fname)
    data = np.asanyarray(nii.dataobj)

    # Header extension (code 44) with the NIfTI-MRS fields
    hdr_codes = nii.header.extensions.get_codes()
    extn = json.loads(nii.header.extensions[hdr_codes.index(44)].get_content())

    if display:
        import matplotlib.pyplot as plt

        dwell_time = float(nii.header['pixdim'][4])
        frequency = extn['SpectrometerFrequency'][0]
        nx, ny, nz, nt = data.shape[:4]
        x, y, z = voxel if voxel is not None else (nx // 2, ny // 2, nz // 2)

        fid = data[x, y, z, :]
        freq = np.fft.fftshift(np.fft.fftfreq(nt, dwell_time))
        # remove the linear phase caused by the start of the sampling at 1.66 ms
        spectrum = np.fft.fftshift(np.fft.fft(fid)) * np.exp(-2j * np.pi * freq * FIRST_SAMPLE)
        ppm = PPM_CENTRE + freq / frequency

        plt.figure()
        plt.plot(ppm, np.real(spectrum))
        plt.xlabel('ppm')
        plt.ylabel('Intensity')
        plt.title(f'Real part of the spectrum, voxel ({x}, {y}, {z})')
        plt.xlim([ppm.max(), ppm.min()])
        plt.show()

    return data, extn


if __name__ == '__main__':
    import sys

    if len(sys.argv) < 2:
        sys.exit('usage: python load_nifti_mrs.py <file.nii.gz>')
    data, header = load_nifti_mrs(sys.argv[1], display=True)
    print('data', data.shape, data.dtype)
    print('header', header)
