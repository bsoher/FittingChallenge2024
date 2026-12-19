function out = dicom2img(input_dir,output_dir)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% This function is used to transformed the dicom data to be .img/.hdr or
% .nii format.
% Input: 
% input_dir:    the directory name of all dicom data located
% output_dir:   the directory name of the transformed data in .img or .nii
%               format
% Output:
% out.files:          the filename of the transformed data
% Designed by Yan Liu on July 14,2014
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
input = dir(strcat(input_dir,'*.IMA'));
if isempty(input)
    input = dir(strcat(input_dir,'*.dcm'));
end
for i=1:length(input)
    job.data{i} = strcat(input_dir,input(i).name);
end

job.root = 'flat';
job.outdir = {output_dir};
job.convopts.format = 'img'; % 'img' -> .img/.hdr format; 'nii'->.nii format
job.convopts.icedims = 0;
job.convopts.meta = 0;
job.protfilter = '.*';
out = spm_run_dicom(job);