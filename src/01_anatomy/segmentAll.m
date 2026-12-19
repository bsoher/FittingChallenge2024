%% Segment the T1-weighted image of every subject and resample its field map
%
% For every subject folder <dataPath>/<ID>_3T/ that holds the unzipped HCP files
%     <ID>_3T_T1w_MPR1.nii, <ID>_3T_FieldMap_Magnitude.nii, <ID>_3T_FieldMap_Phase.nii
% (see prepare.py), prepMask3Dmod.m writes <ID>_3T_segmentation_output.mat with
% the six SPM8 tissue classes, the T1-weighted image and the field map
% interpolated onto the grid of the T1-weighted image.
clc;
clear all;
close all;

addpath('..'); setPath;

fileNameTpm = [spmPath,'toolbox/Seg/TPM.nii'];

%% loop through subjects and segment
d = dir(dataPath);
% remove all files (isdir property is 0)
dfolders = d([d(:).isdir]);
% remove '.' and '..'
dfolders = dfolders(~ismember({dfolders(:).name},{'.','..'}));

for ii = 1:length(dfolders)
    dataName    = dfolders(ii).name,
    subjectPath = [dataPath, dataName, '/'],

    % run segmentation for current subject
    tic;
    prepMask3Dmod
    toc,
end
