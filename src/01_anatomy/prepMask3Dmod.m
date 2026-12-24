%% Segment the T1-weighted image of one subject and resample its field map
% Called by segmentAll.m, which sets subjectPath, dataName and fileNameTpm.

% Parameters for template and I/O data information
input_args.tpm         = fileNameTpm;
input_args.input_dir   = [subjectPath, dataName, '_T1w_MPR1.nii'];
input_args.output_dir  = subjectPath;
input_args.data_format = 'nii';

%% Segmentation
% Parameters for new segment in SPM8
% 1,2,3,4,5,6 slices of segOut represents GM, WM, CSF, Bone, Soft tissue, Air seperately
if ~exist([subjectPath, dataName, '_segmentation_output.mat'],'file')
    segOut = seg_spm8(input_args); % segmentation using new segment in SPM8
    fprintf('Saving segmentation results...'); tic;
    save([subjectPath, dataName, '_segmentation_output.mat'],'segOut');
    fprintf(' done (%ds)\n',round(toc));
else
    fprintf('Loading segmentation results...'); tic;
    load([subjectPath, dataName, '_segmentation_output.mat'],'segOut');
    fprintf(' done (%ds)\n',round(toc));
end

%% load image and coordinate information
% mprage
volumeInfo                 = spm_vol([subjectPath, dataName, '_T1w_MPR1.nii']);
[mprage_data, mprage_coor] = spm_read_vols(volumeInfo);

% B0 map
volumeInfo            = spm_vol([subjectPath, dataName, '_FieldMap_Magnitude.nii']);
b0mag_data = spm_read_vols(volumeInfo);

volumeInfo           = spm_vol([subjectPath, dataName, '_FieldMap_Phase.nii']);
[b0ph_data, b0_coor] = spm_read_vols(volumeInfo);

%% Interpolation
tic;
b0mag_data_interp = griddata(b0_coor(1,:),b0_coor(2,:),b0_coor(3,:),reshape(b0mag_data(:,:,:,1),[],1),...
                             mprage_coor(1,:),mprage_coor(2,:),mprage_coor(3,:),'linear');
b0mag_data_interp = reshape(b0mag_data_interp,size(mprage_data));
b0mag_data_interp(isnan(b0mag_data_interp)) = 0;
toc,

tic;
b0ph_data_interp = griddata(b0_coor(1,:),b0_coor(2,:),b0_coor(3,:),reshape(b0ph_data,[],1),...
                             mprage_coor(1,:),mprage_coor(2,:),mprage_coor(3,:),'linear');
b0ph_data_interp = reshape(b0ph_data_interp,size(mprage_data));
b0ph_data_interp(isnan(b0ph_data_interp)) = 0;
toc,

%% save data
save([subjectPath, dataName, '_segmentation_output.mat'],'-append','b0mag_data_interp','b0ph_data_interp','mprage_data',...
     'b0_coor','mprage_coor');

disp('Done. Saved data.')
