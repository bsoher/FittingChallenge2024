%% Interpolate the lipid reference signal onto the grid of the T1-weighted image
%
% Step 2 of the preparation of lipid reference 1. The lipid signal on the
% MRSI grid is interpolated, time point by time point, onto the 1 mm grid of
% the T1-weighted image of the same session, using the scanner coordinates of
% the DICOM files.
%
% Needs the DICOM files of the in vivo session and the function
% gen_osz_coords, neither of which is included in this repository.
clear all;
close all;
clc;

addpath('../..'); setPath;
addpath('..');   % dicom_data.m, dicom_coor.m
donorPath = [dataPath,'lipid_reference_1/'];   % processed data of the in vivo measurement (not released)

%% Load data
% Directory of MPRAGE DICOM files
mprageDicomPath = 'dicom_sorted/series_4_MEMPR_iso1mm_RMS/';
refDicomPath    = 'dicom_sorted/series_6_B0_mapping_D2/';

% load MPRAGE dicom image
mprage_dir = [donorPath, mprageDicomPath];
temp       = dir(strcat(mprage_dir, '*.IMA'));

for i = 1:length(temp)
    mprage_fileNameArray{i}       = strcat(mprage_dir, temp(i).name);
    mprage_data(:, :, i) = dicom_data(mprage_fileNameArray(i));
end

clear temp;

% Load B0 map dicom image
ref_dir = [donorPath, refDicomPath];
temp    = dir(strcat(ref_dir, '*.IMA'));

for i = 1:length(temp)
    ref_fileNameArray{i}       = strcat(ref_dir, temp(i).name);
    ref_data(:, :, i) = dicom_data(ref_fileNameArray(i));
end

clear temp;

% Interpolation coordinate
[mprage_coor, mprage_posiInfo] = dicom_coor(mprage_fileNameArray);
[ref_coor, ref_posiInfo]       = dicom_coor(ref_fileNameArray);

% generate new coordinates with more z
[Ny_orig, Nx_orig, Nz_orig] = size(ref_data);
Nz_new = round(3.3*36/(106/64));
[ref_coor_os, lost_z]       = gen_osz_coords(ref_coor, Nz_new);

% load lipid MRSI
load([donorPath,'example_lipid_new.mat'],'xtD2HrResLnInterpL');

%% Interpolation
x = ref_coor_os.x_posi(:,:,37-32:37+31);
y = ref_coor_os.y_posi(:,:,37-32:37+31);
z = ref_coor_os.z_posi(:,:,37-32:37+31);

dim_mprage = size(mprage_data);
dim_xt     = size(xtD2HrResLnInterpL);
xtLipRef   = zeros([dim_mprage,dim_xt(4)]);
xtD2HrResLnInterpL = xtD2HrResLnInterpL(end:-1:1,end:-1:1,end:-1:1,:);

tic;
poolObj = parpool;
parfor ind = 1:dim_xt(4)
    xtIm     = xtD2HrResLnInterpL(:,:,:,ind);
    F        = scatteredInterpolant(x(:),y(:),z(:),xtIm(:),'linear','none');
    xtInterp = F(mprage_coor.x_posi(:),mprage_coor.y_posi(:),mprage_coor.z_posi(:));

    xtLipRef(:,:,:,ind) = reshape(xtInterp,size(mprage_data));
end
delete(poolObj);
toc,

%% save data
tic;
save([donorPath,'example_lipid_new.mat'],'-append','xtLipRef');
toc,
