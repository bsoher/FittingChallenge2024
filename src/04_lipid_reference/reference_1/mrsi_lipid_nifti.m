%% Write the lipid reference signal as one NIfTI volume per time point
%
% Step 3 of the preparation of lipid reference 1. The real and imaginary
% parts of every time point are written as separate volumes that carry the
% geometry of the T1-weighted image of the same session, so that the transform
% estimated between that image and a subject (stage 5) can be applied to them.
clear all;
close all;
clc;

addpath('../..'); setPath;
donorPath = [dataPath,'lipid_reference_1/'];   % processed data of the in vivo measurement (not released)

%% load data
tic;
load([donorPath,'example_lipid_new.mat'],'xtLipRef');
xtLipRef(isnan(xtLipRef)) = 0;
xtLipRef = permute(xtLipRef,[3,2,1,4]);
xtLipRef = flip(flip(flip(xtLipRef,1),2),3);
toc,

%% load nifti header information from mprage
mprage_info = niftiinfo([commonPath,'MEMPR_iso1mm_RMS.nii.gz']);
outPath     = [commonPath,'lipid_ref/'];
dim         = size(xtLipRef);
parts       = {'r','i'};

for ind = 1:dim(4)
    for indp = 1:2
        fileName = [outPath,'xtlipRef_echo_',num2str(ind),'_',parts{indp}];
        if indp == 1
            % real part
            temp_data = squeeze(real(xtLipRef(:,:,:,ind)));
        else
            % imaginary part
            temp_data = squeeze(imag(xtLipRef(:,:,:,ind)));
        end
        niftiwrite(temp_data,fileName,'Compressed',true);

        % modify nifti header
        naive_info = niftiinfo(fileName);
        naive_info.SpaceUnits            = mprage_info.SpaceUnits;
        naive_info.FrequencyDimension    = mprage_info.FrequencyDimension;
        naive_info.PhaseDimension        = mprage_info.PhaseDimension;
        naive_info.SpatialDimension      = mprage_info.SpatialDimension;
        naive_info.TransformName         = mprage_info.TransformName;
        naive_info.Transform             = mprage_info.Transform;
        naive_info.Qfactor               = mprage_info.Qfactor;
        naive_info.MultiplicativeScaling = mprage_info.MultiplicativeScaling;

        naive_info.raw.pixdim     = mprage_info.raw.pixdim;
        naive_info.raw.vox_offset = mprage_info.raw.vox_offset;
        naive_info.raw.scl_slope  = mprage_info.raw.scl_slope;
        naive_info.raw.xyzt_units = mprage_info.raw.xyzt_units;
        naive_info.raw.qform_code = mprage_info.raw.qform_code;
        naive_info.raw.sform_code = mprage_info.raw.sform_code;
        naive_info.raw.quatern_b  = mprage_info.raw.quatern_b;
        naive_info.raw.quatern_c  = mprage_info.raw.quatern_c;
        naive_info.raw.quatern_d  = mprage_info.raw.quatern_d;
        naive_info.raw.qoffset_x  = mprage_info.raw.qoffset_x;
        naive_info.raw.qoffset_y  = mprage_info.raw.qoffset_y;
        naive_info.raw.qoffset_z  = mprage_info.raw.qoffset_z;
        naive_info.raw.srow_x     = mprage_info.raw.srow_x;
        naive_info.raw.srow_y     = mprage_info.raw.srow_y;
        naive_info.raw.srow_z     = mprage_info.raw.srow_z;

        % rewrite nii
        niftiwrite(temp_data,fileName,naive_info,'Compressed',true);
    end
end
