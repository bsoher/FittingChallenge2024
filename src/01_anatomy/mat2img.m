function out = mat2img (input_data,voxel_size,orign,datatype, desription,output_dir)
%% This function is used to transform the .mat data to .img/.hdr data
% Input:
% input_data:   .mat data;
% voxel_size:   A matrix to describe the voxel size in millimeter for each
%				dimension. Default is [1 1 1];
% orign:        The AC orign. Default is [0 0 0];
% datatype:     Storage data type: 2 - uint8,  4 - int16,  8 - int32,  16 - float32,
%               64 - float64,  128 - RGB24; Default will use the data type of 'img' matrix
%               For RGB image, you must specify it to 128.
% description:	Description of data. Default is ''.
%
% Output:
% output_dir:   Directory of the transformed ANALYZE 7.5 format data file
%
% Created by Yan Liu on July 14,2014
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
out = make_ana(input_data,voxel_size, orign, datatype, desription);
save_untouch_nii(out, output_dir);

