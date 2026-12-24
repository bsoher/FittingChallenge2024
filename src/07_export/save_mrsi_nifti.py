"""
Write the MRSI signals of one dataset as NIfTI-MRS files.

Reads the .mat file written by 06_synthesis/f_mrsi_sim_all.m and writes one
NIfTI-MRS file per signal. This is the script that produced the
*_mrs_fids_*.nii.gz files of the released datasets; the anatomical images,
the field map, the brain mask and the metabolite maps were written with
save_nifti_mrs.py.

    training data
        python save_mrsi_nifti.py --mat_fname Sub5_all.mat --output_fold Sub5
    testing data (blind file, composite signal only)
        python save_mrsi_nifti.py --mat_fname TestSub2.mat --output_fold TestSub2 --fields xtAll

Array orientation: with (d1, d2, z, t) the dimensions of the MATLAB array, the
NIfTI array is (d2, d1, z, t) with d1 and z reversed. TestSub1 and TestSub10
were exported with d2 reversed as well (--flip_first_axis), so the MRSI files
of these two datasets are mirrored along the first NIfTI axis relative to the
.mat file and to the anatomical NIfTI files of the same dataset.

Header: the files distributed during the challenge carried a spectrometer
frequency of 127.73 MHz and a placeholder affine (voxel size 10000). The
archived record carries 123.24 MHz and the voxel size 2.8 x 3.5 x 4.0 mm,
which are the defaults here.

Needs numpy, h5py, nibabel and nifti_mrs (https://github.com/wtclarke/nifti_mrs_tools).
"""
# Python modules
import argparse, os, h5py
from datetime import datetime

# Third party modules
import numpy as np
import nibabel as nib
from nifti_mrs.create_nmrs import gen_nifti_mrs_hdr_ext
from nifti_mrs.hdr_ext import Hdr_Ext

def save_nifti_mrs(data, fname, b0, dwell, nucleus='1H', affine=None, no_conj=True, comment=''):
    """
    data    numpy.array, complex at least 4D (max 7) (nz, ny, nx, nt)
    fname   string, name for data file output
    b0      float, center frequency in MHz (ex. 127.8)
    dwell   float, spectral (4th dimension) dwell time in seconds
    nucleus keyword, string, default '1H'
    affine  keyword, numpy.array, float, 4x4 orientation/position affine, default=None
    no_conj keyword, bool, If true stops conjugation of data on creation, default=True
    comment keyword, string, description of the data stored in the header extension

    Note. below we call the nifti-mrs.gen_nifti_mrs_hdr_ext() method rather
    than the nifti-mrs.gen_nifti_mrs() method so we can create our own header
    and populate it with some standard and user-defined entries ourselves.
    """
    # data array has to be at least 4D - reshape if needed
    while data.ndim < 4:
        tmp = list(data.shape)
        tmp.insert(data.ndim,1)
        data.shape = tmp

    if not np.iscomplex(data).any():
        data = data + 1j*0

    # We create our own header extension object here so we can
    # populate it with our own standard and user-defined values
    #
    # Header has two required arguments (frequency and nucleus)
    meta = Hdr_Ext(spec_frequency=b0, resonant_nucleus=nucleus)

    # standard NIfTI-MRS header entries
    meta.set_standard_def('ConversionMethod', 'save_mrsi_nifti.py')
    conversion_time = datetime.now().isoformat(sep='T', timespec='milliseconds')
    meta.set_standard_def('ConversionTime', conversion_time)

    # user-defined header entry
    if comment:
        meta.set_user_def('Comment', comment, 'Description of the saved data.')

    # The data are simulated and have no scanner coordinates: the affine
    # holds the voxel size only.
    if affine is None:
        affine = np.diag(np.array([2.8, 3.5, 4.0, 1]))
    nifti_orientation = NIFTIOrient(affine)

    img = gen_nifti_mrs_hdr_ext(data, dwell, meta,
                                affine=nifti_orientation.Q44, no_conj=no_conj)
    img.save(fname + '.nii.gz')

def load_mat_file(file_path):
    """
    Loads a .mat file and converts all variables stored as arrays to NumPy arrays.

    Parameters:
    file_path (str): The path to the .mat file.

    Returns:
    dict: A dictionary where the keys are variable names and the values are NumPy arrays.
    """
    data = {}

    if not os.path.isfile(file_path):
        raise FileNotFoundError(f"The file {file_path} does not exist.")

    # Open the .mat file
    with h5py.File(file_path, 'r') as mat_file:
        # Iterate over each item in the file
        for key in mat_file.keys():
            # Get the dataset
            item = mat_file[key]
            # Check if the item is a dataset
            if isinstance(item, h5py.Dataset):
                data[key] = convert_to_numpy(item)
            elif isinstance(item, h5py.Group):
                # If it's a group, recursively load the data
                data[key] = load_group(item)

    return data

def convert_to_numpy(item):
    """
    Converts an HDF5 dataset to a NumPy array, handling structured arrays with complex numbers.

    Parameters:
    item (h5py.Dataset): The HDF5 dataset to convert.

    Returns:
    np.ndarray: The converted NumPy array.
    """
    array_data = np.array(item)

    if array_data.dtype.names is not None:
        # Handle structured arrays with fields like 'real' and 'imag'
        if 'real' in array_data.dtype.names and 'imag' in array_data.dtype.names:
            array_data = array_data['real'] + 1j * array_data['imag']

    # Handle the conversion from MATLAB's column-major order to NumPy's row-major order
    if array_data.ndim == 2:
        array_data = array_data.T
    elif array_data.ndim == 3:
        array_data = array_data.transpose(2, 1, 0)
    elif array_data.ndim == 4:
        array_data = array_data.transpose(2, 3, 1, 0)

    return array_data


#------------------------------------------------------------------------------
# The following code is from spec2nii
#
#  Author: William Clarke <william.clarke@ndcn.ox.ac.uk>
#  Copyright (C) 2020 University of Oxford

class NIFTIOrient:
    def __init__(self, affine):
        self.Q44 = affine
        qb, qc, qd, qx, qy, qz, dx, dy, dz, qfac = nifti_mat44_to_quatern(affine)
        self.qb = qb
        self.qc = qc
        self.qd = qd
        self.qx = qx
        self.qy = qy
        self.qz = qz
        self.dx = dx
        self.dy = dy
        self.dz = dz
        self.qfac = qfac


def nifti_mat44_to_quatern(R):
    """4x4 affine to quaternion representation."""
    # offset outputs are read out of input matrix
    qx = R[0, 3]
    qy = R[1, 3]
    qz = R[2, 3]

    # load 3x3 matrix into local variables
    r11 = R[0, 0]
    r12 = R[0, 1]
    r13 = R[0, 2]
    r21 = R[1, 0]
    r22 = R[1, 1]
    r23 = R[1, 2]
    r31 = R[2, 0]
    r32 = R[2, 1]
    r33 = R[2, 2]

    # compute lengths of each column; these determine grid spacings
    xd = np.sqrt(r11 * r11 + r21 * r21 + r31 * r31)
    yd = np.sqrt(r12 * r12 + r22 * r22 + r32 * r32)
    zd = np.sqrt(r13 * r13 + r23 * r23 + r33 * r33)

    # if a column length is zero, patch the trouble
    if xd == 0.0:
        r11 = 1.0
        r21 = 0.0
        r31 = 0.0
        xd = 1.0
    if yd == 0.0:
        r22 = 1.0
        r12 = 0.0
        r32 = 0.0
        yd = 1.0
    if zd == 0.0:
        r33 = 1.0
        r13 = 0.0
        r23 = 0.0
        zd = 1.0

    # assign the output lengths
    dx = xd
    dy = yd
    dz = zd

    # normalize the columns
    r11 /= xd
    r21 /= xd
    r31 /= xd
    r12 /= yd
    r22 /= yd
    r32 /= yd
    r13 /= zd
    r23 /= zd
    r33 /= zd

    zd = r11 * r22 * r33\
        - r11 * r32 * r23\
        - r21 * r12 * r33\
        + r21 * r32 * r13\
        + r31 * r12 * r23\
        - r31 * r22 * r13
    # zd should be -1 or 1

    if zd > 0:  # proper
        qfac = 1.0
    else:  # improper ==> flip 3rd column
        qfac = -1.0
        r13 *= -1.0
        r23 *= -1.0
        r33 *= -1.0

    # now, compute quaternion parameters
    a = r11 + r22 + r33 + 1.0
    if a > 0.5:  # simplest case
        a = 0.5 * np.sqrt(a)
        b = 0.25 * (r32 - r23) / a
        c = 0.25 * (r13 - r31) / a
        d = 0.25 * (r21 - r12) / a
    else:  # trickier case
        xd = 1.0 + r11 - (r22 + r33)  # 4*b*b
        yd = 1.0 + r22 - (r11 + r33)  # 4*c*c
        zd = 1.0 + r33 - (r11 + r22)  # 4*d*d
        if xd > 1.0:
            b = 0.5 * np.sqrt(xd)
            c = 0.25 * (r12 + r21) / b
            d = 0.25 * (r13 + r31) / b
            a = 0.25 * (r32 - r23) / b
        elif yd > 1.0:
            c = 0.5 * np.sqrt(yd)
            b = 0.25 * (r12 + r21) / c
            d = 0.25 * (r23 + r32) / c
            a = 0.25 * (r13 - r31) / c
        else:
            d = 0.5 * np.sqrt(zd)
            b = 0.25 * (r13 + r31) / d
            c = 0.25 * (r23 + r32) / d
            a = 0.25 * (r21 - r12) / d

        if a < 0.0:
            b = -b
            c = -c
            d = -d

    qb = b
    qc = c
    qd = d
    return qb, qc, qd, qx, qy, qz, dx, dy, dz, qfac

def load_group(group):
    """Loads the datasets of an HDF5 group into a dictionary."""
    data = {}
    for key in group.keys():
        item = group[key]
        if isinstance(item, h5py.Dataset):
            data[key] = convert_to_numpy(item)
        elif isinstance(item, h5py.Group):
            data[key] = load_group(item)
    return data


# names of the output files of the released datasets
OUTPUT_NAMES = {'xtAll': 'mrs_fids_si_data',
                'xtMeta': 'mrs_fids_metabolites',
                'xtNuisance': 'mrs_fids_nuisance'}
COMMENTS = {'xtAll': 'Composite MRSI signal.',
            'xtMeta': 'Metabolite signal (ground truth).',
            'xtNuisance': 'Nuisance signal: residual water and lipid (ground truth).'}

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Write the MRSI signals of a .mat file as NIfTI-MRS')
    parser.add_argument('--mat_fname', required=True, help='Path to mat file')
    parser.add_argument('--output_fold', required=True, help='Output folder')
    parser.add_argument('--fields', nargs='+', default=['xtMeta', 'xtNuisance', 'xtAll'],
                        help='Signals to export (default: xtMeta xtNuisance xtAll; blind testing files: xtAll)')
    parser.add_argument('--prefix', default=None,
                        help='Prefix of the output files (default: name of the output folder)')
    parser.add_argument('--b0', type=float, default=123.24,
                        help='Spectrometer frequency in MHz written to the header (default 123.24)')
    parser.add_argument('--flip_first_axis', action='store_true',
                        help='Reverse the first NIfTI axis as well (as done for TestSub1 and TestSub10)')
    args_p = parser.parse_args()

    if not os.path.isdir(args_p.output_fold):
        os.makedirs(args_p.output_fold)
    prefix = args_p.prefix
    if prefix is None:
        prefix = os.path.basename(os.path.normpath(args_p.output_fold))

    data = load_mat_file(args_p.mat_fname)

    # Time and frequency parameters
    t = data['t'].flatten()
    dwell = t[1] - t[0]

    for name in args_p.fields:
        x = np.flip(np.flip(data[name], axis=2), axis=1)
        if args_p.flip_first_axis:
            x = np.flip(x, axis=0)
        fname_out = prefix + '_' + OUTPUT_NAMES.get(name, name)
        save_nifti_mrs(x, os.path.join(args_p.output_fold, fname_out), args_p.b0, dwell,
                       comment=COMMENTS.get(name, name))
