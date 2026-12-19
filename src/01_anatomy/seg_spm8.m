function [seg_output,seg_info ]= seg_spm8(input_args)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% This function is used to obtain segmented tissue images using new segment in SPM8
% Input: 
% data_format:      Data format of the input data ('dicom' or 'mat' format)
% input_dir:        Directory where input dicom data located
% output_dir:       Directory where the data format transformation results 
%                   and segmented results are saved
% tpm:              Tissue template 
% input_data:       Input data in .mat format
% voxel_size:       A matrix to describe the voxel size in millimeter for each
%                   dimension. Default is [1 1 1];
% orign:            The AC orign. Default is [0 0 0];
% datatype:         Storage data type: 2 - uint8,  4 - int16,  8 - int32,  16 - float32,
%                   64 - float64,  128 - RGB24; Default will use the data type of 'img' matrix
%                   For RGB image, you must specify it to 128.
% description:      Description of data. Default is ''.
% job:              Settings used in new segment in SPM8.
% Output:
% seg_img:          Segmentation information;
%
% Created by Yan Liu on July 16,2014
%  Modified by Yan Liu on July 31,2014.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    data_format     = input_args.data_format;
    input_dir       = input_args.input_dir;
    output_dir      = input_args.output_dir;
    tpm             = input_args.tpm;

    %% Data format transformation (from dicom format or .mat format to be .img/.hdr format)
    if strcmp(data_format,'dicom')==1
        out             = dicom2img(input_dir,output_dir); 
        seg_input       = out.files{1};
    elseif strcmp(data_format,'img')==1
        seg_input       = input_dir;
    elseif strcmp(data_format,'nii')==1
        seg_input       = input_dir;
    elseif strcmp(data_format,'mat')==1
        out             = mat2img (input_data,[1,1,1],[0,0,0],'int16', '',output_dir);
        seg_input       = strcat(output_dir,'.img');
    end
    %% Obtain segmented tissues using new segment in spm8
    if ~isfield(input_args,'job')
        job.channel.vols                        = {seg_input};
        job.channel.biasreg                     = 1e-3;
        job.channel.biasfwhm                    = 60;
        job.channel.write                       = [0 0];
        job.tissue(1).tpm                       = strcat(input_args.tpm,',1');
        job.tissue(1).ngaus                     = 2;
        job.tissue(1).native                    = [1 0];
        job.tissue(1).warped                    = [0 0];
        job.tissue(2).tpm                       = strcat(input_args.tpm,',2');
        job.tissue(2).ngaus                     = 2;
        job.tissue(2).native                    = [1 0];
        job.tissue(2).warped                    = [0 0];
        job.tissue(3).tpm                       = strcat(input_args.tpm,',3');
        job.tissue(3).ngaus                     = 2;
        job.tissue(3).native                    = [1 0];
        job.tissue(3).warped                    = [0 0];
        job.tissue(4).tpm                       = strcat(input_args.tpm,',4');
        job.tissue(4).ngaus                     = 3;
        job.tissue(4).native                    = [1 0];
        job.tissue(4).warped                    = [0 0];
        job.tissue(5).tpm                       = strcat(input_args.tpm,',5');
        job.tissue(5).ngaus                     = 4;
        job.tissue(5).native                    = [1 0];
        job.tissue(5).warped                    = [0 0];
        job.tissue(6).tpm                       = strcat(input_args.tpm,',6');
        job.tissue(6).ngaus                     = 2;
        job.tissue(6).native                    = [1 0];
        job.tissue(6).warped                    = [0 0];
        job.warp.mrf                            = 0;
        job.warp.reg                            = 4;
        job.warp.affreg                         = 'mni';
        job.warp.samp                           = 3;
        job.warp.write                          = [0 0];
    else 
        job.channel.vols                        = {seg_input};
        job                                     = input_args.job;
    end

    if ~isfield(input_args,'img_name')
        tic
        display('Segmentation Begin....');
        seg_info                                = spm_preproc_run(job,'run');
        for i = 1:length(seg_info.tiss);
            img_name{i}                         = seg_info.tiss(i).c{1};
        end
        display('Segmentation Completed');
        toc
    else
        for i = 1:length(input_args.img_name)
            img_name{i}                         = input_args.img_name{i};
        end
    end

    for i = 1:length(img_name)
        try 
            temp                                = load_nii(img_name{i});
        catch err
            temp                                = load_untouch_nii(img_name{i});
        end
        temp                                    = permute(double(temp.img),[3,2,1]);
        seg_output(:,:,:,i)                     = flipdim(flipdim(flipdim(temp,1),2),3);
    end
end

