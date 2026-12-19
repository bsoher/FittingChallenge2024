function [coor,posiInfo] = dicom_coor(fileNameArray)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% This function is used to acquire the coordinates of pixels in the plane where the input point located
% Input:
% fileNameArray:                           Filename array of dicom data in the directory of input_dir;
% Output: 
% coor:                                    Coordinates of all pixels in the same slice
% posiInfo:                                Information of dicom data;
%
% Created by Yan Liu on July 21,2014
% Modified by Yan Liu on July 31,2014.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Input parameters
input=fileNameArray;
get_position                    = zeros(3,length(input));
get_angle                       = zeros(6,length(input));
for i=1:length(input)
    info{i}                     = dicominfo(input{i}); 
    get_position(:,i)           = info{i}.ImagePositionPatient; 
    get_angle(:,i)              = info{i}.ImageOrientationPatient; 
end
%% Get more detail information about position and angle
x_position                      = get_position(1,:);
y_position                      = get_position(2,:);
z_position                      = get_position(3,:);
row_angle                       = get_angle(1:3,:);
col_angle                       = get_angle(4:6,:);
Rows                            = info{1}.Rows;
Columns                         = info{1}.Columns;
Length                          = length(input);
r_spacing                       = info{1}.PixelSpacing(1);
c_spacing                       = info{1}.PixelSpacing(2);
%% Acquire the pixels' coordinates  of the plane where the first column points located
x_posi                          = zeros(Rows,Columns,Length);
y_posi                          = zeros(Rows,Columns,Length);
z_posi                          = zeros(Rows,Columns,Length);
for k = 1:double(Length)
    for i = 1:double(Rows)
        for j = 1:double(Columns)
            x_posi(i,j,k)       = x_position(k)+(i-1)*c_spacing*col_angle(1)+(j-1)*r_spacing*row_angle(1); 
            y_posi(i,j,k)       = y_position(k)+(i-1)*c_spacing*col_angle(2)+(j-1)*r_spacing*row_angle(2);
            z_posi(i,j,k)       = z_position(k)+(i-1)*c_spacing*col_angle(3)+(j-1)*r_spacing*row_angle(3);
        end
    end
end
%% Output results
coor.x_posi                     = x_posi;
coor.y_posi                     = y_posi;
coor.z_posi                     = z_posi;
posiInfo                        = info;
