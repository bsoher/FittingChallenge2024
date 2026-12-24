function output_data  = dicom_data(fileNameArray)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% This function is used to acquire the position information from dicom data
% Input:
% fileNameArray:                Filename array of the input dicom file
%
% Output:
% output_data:                  dicom data read by dicomread
%                               
% Created by Yan Liu on July 17,2014
% Modified by Yan Liu on July 31,2014.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for i=1:length(fileNameArray)
    output_data(:,:,i)             = double(dicomread(fileNameArray{i})); 
end

