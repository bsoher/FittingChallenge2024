#!/bin/bash
# Apply the transform estimated by register_donor_to_subject.sh to the lipid
# reference signal. Every time point (386 in total) is stored as two volumes,
# the real part (_r) and the imaginary part (_i), and each volume is resampled
# onto the grid of the T1-weighted image of the subject with the default
# (linear) interpolation of antsApplyTransforms. The result is written to
#     <data folder>/<subject>/lipid_registered/Lipid2T1w_echo_<n>_{r,i}.nii.gz
#
# usage:  ./apply_transform.sh <data folder> <lipid reference folder> <subject> [<subject> ...]
# e.g.    ./apply_transform.sh ../data ../common/lipid_ref 146432_3T 148335_3T
#
# Lipid reference 1 (lipid_ref) was used for all subjects except 872764_3T
# (TestSub5), which used lipid reference 2 (lipid_ref_new). Needs ANTs on the
# PATH.

set -e
if [ $# -lt 3 ]; then
    sed -n '2,15p' "$0"
    exit 1
fi

data_folder_base=$(cd "$1" && pwd)
lipid_ref_folder=$(cd "$2" && pwd)
shift 2

for study_id in "$@"; do
    echo "$study_id"
    subject_folder=$data_folder_base/$study_id
    mkdir -p "$subject_folder/lipid_registered"

    for ind in $(seq 1 386); do
        for part in r i; do
            antsApplyTransforms \
            -d 3 \
            -i "$lipid_ref_folder/xtlipRef_echo_${ind}_${part}.nii.gz" \
            -r "$subject_folder/scans/103_T1w/NIFTI/${study_id}_T1w_MPR1.nii.gz" \
            -t "$subject_folder/MEMPR2T1w_1Warp.nii.gz" \
            -t "$subject_folder/MEMPR2T1w_0GenericAffine.mat" \
            -o "$subject_folder/lipid_registered/Lipid2T1w_echo_${ind}_${part}.nii.gz"
        done
    done
done
