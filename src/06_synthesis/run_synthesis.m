%% Synthesize the MRSI data of the subjects listed in subjects.csv
%
% For every subject the four steps below are run in this order:
%   1. f_mrsi_sim_lipid_all   lipid signal, B0 map and tissue maps (128 x 128 x 64)
%   2. f_mrsi_sim_water_all   residual water signal                (128 x 128 x 64)
%   3. f_mrsi_sim_meta_all    metabolite and macromolecular signals (64 x 64 x 32)
%   4. f_mrsi_sim_all         k-space truncation, summation, noise, output files
%
% Stages 1 to 5 of the pipeline must have been run before (see README).
clear all;
close all;
clc;

addpath('..'); setPath;

subjects = readtable([repoPath,'subjects.csv'],'Delimiter',',');

% select the subjects to run, e.g. one partition or a list of release names
% subjects = subjects(strcmp(subjects.partition,'training'),:);
% subjects = subjects(ismember(subjects.release_id,{'Sub5','Sub6'}),:);

for ind = 1:height(subjects)
    SubjectID = subjects.hcp_id{ind};
    partition = subjects.partition{ind};

    tic;
    disp([SubjectID,': f_mrsi_sim_lipid_all']);
    f_mrsi_sim_lipid_all(SubjectID,subjects.rot_angle(ind),subjects.z_start(ind),subjects.z_end(ind),dataPath,subjects.df(ind));
    toc,

    tic;
    disp([SubjectID,': f_mrsi_sim_water_all']);
    f_mrsi_sim_water_all(SubjectID,dataPath,commonPath);
    toc,

    tic;
    disp([SubjectID,': f_mrsi_sim_meta_all']);
    f_mrsi_sim_meta_all(SubjectID,dataPath,commonPath);
    toc,

    tic;
    disp([SubjectID,': f_mrsi_sim_all']);
    noise_r    = subjects.noise_r(ind);
    lipid_r    = subjects.lipid_r(ind);
    baseline_r = subjects.baseline_r(ind);
    if strcmp(partition,'training')
        f_mrsi_sim_all(SubjectID,dataPath,commonPath,partition,noise_r,lipid_r);
    else
        % blind file and ground-truth file (two independent noise realizations)
        f_mrsi_sim_all(SubjectID,dataPath,commonPath,partition,noise_r,lipid_r,baseline_r,0);
        f_mrsi_sim_all(SubjectID,dataPath,commonPath,partition,noise_r,lipid_r,baseline_r,1);
    end
    toc,
end
