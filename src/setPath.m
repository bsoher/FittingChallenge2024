%% Set data and library paths
% Every script of this repository starts with
%     addpath('..'); setPath;
% and is meant to be run from the folder it is in (scripts in a subfolder of
% a stage folder use addpath('../..')).
%
%   dataPath    one folder per subject, named by its HCP ID (<ID>_3T)
%   commonPath  files shared by all subjects (see README, "Input files")
%   libPath     helper functions of this repository
%   spmPath     SPM8 (not included, see README, "Requirements")
repoPath   = [fileparts(mfilename('fullpath')), '/'];
dataPath   = [repoPath, 'data/'];
commonPath = [repoPath, 'common/'];
libPath    = [repoPath, 'util/'];
spmPath    = [libPath, 'spm8/'];

addpath([libPath, 'utility/']);
addpath([libPath, 'dicm2nii/']);
addpath([libPath, 'rf/']);
if exist(spmPath, 'dir')
    addpath(genpath(spmPath));
end
