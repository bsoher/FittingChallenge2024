#!/bin/bash
# Register the T1-weighted image of the lipid reference measurement to the
# T1-weighted image of a subject (ANTs, rigid + affine + deformable SyN).
#
# The subject image is the fixed image and the image of the reference
# measurement is the moving image, so the forward transform
#     MEMPR2T1w_0GenericAffine.mat, MEMPR2T1w_1Warp.nii.gz
# written into the subject folder maps the lipid reference signal onto the
# subject (apply_transform.sh).
#
# usage:  ./register_donor_to_subject.sh <data folder> <reference T1w image> <subject> [<subject> ...]
# e.g.    ./register_donor_to_subject.sh ../data ../common/MEMPR_iso1mm_RMS.nii.gz 146432_3T 148335_3T
#
# Lipid reference 1 (MEMPR_iso1mm_RMS.nii.gz) was used for all subjects except
# 872764_3T (TestSub5), which used lipid reference 2 (MEMPRAGE_RMS.nii.gz).
# Needs ANTs on the PATH. Number of threads: 6, as in the original runs.

set -e
if [ $# -lt 3 ]; then
    sed -n '2,17p' "$0"
    exit 1
fi

script_dir=$(cd "$(dirname "$0")" && pwd)
data_folder_base=$(cd "$1" && pwd)
donor_t1w=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
shift 2

for study_id in "$@"; do
    cd "$data_folder_base/$study_id"
    "$script_dir/ANTsRegistrationSyN.sh" \
    -n 6 \
    -d 3 \
    -f "$data_folder_base/$study_id/scans/103_T1w/NIFTI/${study_id}_T1w_MPR1.nii.gz" \
    -m "$donor_t1w" \
    -o MEMPR2T1w_
done
