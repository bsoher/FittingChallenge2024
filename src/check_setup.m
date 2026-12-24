%% Check which inputs and tools of the pipeline are present
%
% Run this script first. It lists, stage by stage, what is in place and what
% is missing, and says where each missing item comes from. Nothing is
% computed or changed.
run(fullfile(fileparts(mfilename('fullpath')), 'setPath.m'));

fprintf('\nRepository: %s\n', repoPath);
ok      = {'missing', 'found  '};
zenodo  = 'Zenodo record of the dataset';
hasFile = @(f) exist(f, 'file') == 2;
hasDir  = @(f) exist(f, 'dir') == 7;
hasFun  = @(f) any(exist(f) == [2 3 5 6]);

fprintf('\nFiles in common/\n');
items = { ...
    'slr40_8k.mat',            'in this repository (output of stage 2)',  hasFile([commonPath,'slr40_8k.mat']); ...
    'meta_mm_basis.mat',       'in this repository (output of stage 3)',  hasFile([commonPath,'meta_mm_basis.mat']); ...
    'wet1_suppression.mat',    zenodo,                                    hasFile([commonPath,'wet1_suppression.mat']); ...
    'MEMPR_iso1mm_RMS.nii.gz', zenodo,                                    hasFile([commonPath,'MEMPR_iso1mm_RMS.nii.gz']); ...
    'lipid_ref/',              [zenodo,' (unpack lipid_ref.tar)'],        hasFile([commonPath,'lipid_ref/xtlipRef_echo_386_i.nii.gz']); ...
    'MEMPRAGE_RMS.nii.gz',     [zenodo,' (TestSub5 only)'],               hasFile([commonPath,'MEMPRAGE_RMS.nii.gz']); ...
    'lipid_ref_new/',          [zenodo,' (unpack lipid_ref_new.tar; TestSub5 only)'], hasFile([commonPath,'lipid_ref_new/xtlipRef_echo_386_i.nii.gz'])};
for ind = 1:size(items,1)
    fprintf('  %s  %-24s %s\n', ok{items{ind,3}+1}, items{ind,1}, items{ind,2});
end

fprintf('\nSoftware\n');
[status, ~] = system('command -v antsRegistration');
items = { ...
    'SPM8 (util/spm8/)',                     'stage 1', hasDir(spmPath) && hasFun('spm_preproc_run'); ...
    'NIfTI toolbox (load_nii, make_ana)',    'stage 1', hasFun('load_nii') && hasFun('make_ana'); ...
    'ANTs (antsRegistration on the PATH)',   'stage 5', status == 0; ...
    'imrotate3, imregtform, imwarp, imfill', 'stage 6, Image Processing Toolbox', hasFun('imrotate3') && hasFun('imregtform') && hasFun('imwarp') && hasFun('imfill'); ...
    'niftiread, niftiwrite',                 'stages 4 and 6', hasFun('niftiread') && hasFun('niftiwrite'); ...
    'parpool',                               'stage 6, Parallel Computing Toolbox', hasFun('parpool'); ...
    'rfslr, rab',                            'stage 2 only (its output is in common/)', hasFun('rfslr') && hasFun('rab'); ...
    'nsRm3D, mpocs3d, gen_osz_coords',       'stage 4 only (its output is on Zenodo)', hasFun('nsRm3D') && hasFun('mpocs3d') && hasFun('gen_osz_coords')};
for ind = 1:size(items,1)
    fprintf('  %s  %-38s %s\n', ok{items{ind,3}+1}, items{ind,1}, items{ind,2});
end

fprintf('\nSubjects in %s\n', dataPath);
lines = strsplit(strtrim(fileread([repoPath,'subjects.csv'])), sprintf('\n'));
fprintf('  %-10s %-11s %-9s %-9s %-10s %-9s %s\n', 'dataset', 'HCP folder', 'T1w', 'segment.', 'registered', 'baseline', 'output');
nReady = 0;
for ind = 2:numel(lines)
    c    = strsplit(strtrim(lines{ind}), ',', 'CollapseDelimiters', false);
    id   = c{2};
    p    = [dataPath, id, '/'];
    test = ~strcmp(c{3}, 'training');
    s    = [hasFile([p,'scans/103_T1w/NIFTI/',id,'_T1w_MPR1.nii.gz']), ...
            hasFile([p,id,'_segmentation_output.mat']), ...
            hasFile([p,'lipid_registered/Lipid2T1w_echo_386_i.nii.gz']), ...
            hasFile([p,id,'_all_baselines.mat']), ...
            hasFile([p,id,'_all.mat'])];
    mark = {'-', 'yes'};
    base = mark{s(4)+1};
    if ~test
        base = 'not used';
    end
    fprintf('  %-10s %-11s %-9s %-9s %-10s %-9s %s\n', c{1}, id, mark{s(1)+1}, mark{s(2)+1}, mark{s(3)+1}, base, mark{s(5)+1});
    nReady = nReady + (s(2) && s(3) && (s(4) || ~test));
end
fprintf('\n%d of %d subjects are ready for 06_synthesis/run_synthesis.m.\n', nReady, numel(lines)-1);
fprintf('HCP data: https://www.humanconnectome.org (S1200 release, unprocessed structural 3T package).\n');
fprintf('See README.md, "Regenerating the data", for the order of the stages.\n\n');
