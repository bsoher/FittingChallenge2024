function f_mrsi_sim_all(SubjectID,dataPath,commonPath,partition,noise_r,lipid_r,baseline_r,truth_on)
% Assemble the MRSI data of one subject from its signal components.
%
%   SubjectID   HCP ID of the subject, e.g. '146432_3T'
%   dataPath    folder that holds the subject folders
%   commonPath  folder that holds meta_mm_basis.mat
%   partition   'training'  metabolites + macromolecules + water + lipid + noise
%               'testing1'  as 'training', plus the spectral baseline
%                           (sub-challenge 1)
%               'testing2'  metabolites + macromolecules + baseline + noise,
%                           no water and no lipid (sub-challenge 2)
%   noise_r     noise level relative to the training data (default 1)
%   lipid_r     lipid amplitude relative to the training data (default 1)
%   baseline_r  scaling of the baseline signal (default 0.2; not used for
%               'training')
%   truth_on    testing partitions only: false writes the blind file
%               <ID>_all.mat, true writes <ID>_all_truth.mat with all
%               components (default false)
%
% Reads   <ID>/<ID>_water.mat, <ID>/<ID>_lipid.mat, <ID>/<ID>_meta_mm.mat
%         <ID>/<ID>_all_baselines.mat   (testing partitions; baseline signals
%                                        generated with MRS-Sim, see README)
% Writes  <ID>/<ID>_all.mat or <ID>/<ID>_all_truth.mat
%
% The noise is drawn anew at every call. The blind file and the truth file of
% a testing subject were written by two calls, so their xtAll arrays hold the
% same signal with two independent noise realizations.
    if nargin < 5
        noise_r = 1;
    end

    if nargin < 6
        lipid_r = 1;
    end

    if nargin < 7
        baseline_r = 0.2;
    end

    if nargin < 8
        truth_on = false;
    end

    nuisance_on = ~strcmp(partition,'testing2');
    baseline_on = ~strcmp(partition,'training');

    % load data
    if nuisance_on
        % load water data
        load([dataPath,SubjectID,'/',SubjectID,'_water.mat'],'xtWaterWet');

        % load lipid data
        load([dataPath,SubjectID,'/',SubjectID,'_lipid.mat'],'Iref','t','dt','xtLipid');
    else
        load([dataPath,SubjectID,'/',SubjectID,'_lipid.mat'],'Iref','t','dt');
    end

    % load metabolite data
    load([dataPath,SubjectID,'/',SubjectID,'_meta_mm.mat'],'IrefLr','xtMeta','xtMM','metaMap','B0mapLr','tissue_mapLr');

    load([commonPath,'meta_mm_basis.mat'],'VtMeta','VtMM','hzpppm','ppmoff');

    % synthesize data
    dim    = size(xtMeta);
    noise  = noise_r*0.001*(randn(dim)+1i*randn(dim));
    xtMeta = flip(flip(permute(xtMeta,[2,1,3,4]),3),1);
    xtMM   = flip(flip(permute(xtMM,[2,1,3,4]),3),1);

    if nuisance_on
        % k-space truncation of the water and lipid signals to the final matrix
        xtLipid    = lipid_r*8e4*xtLipid;
        xtLipid    = mifft3d(mtr3d(mfft3d(xtLipid,1,1),dim,1),1,1);
        xtWaterWet = mifft3d(mtr3d(mfft3d(xtWaterWet,1,1),dim,1),1,1);

        xtWaterWet = flip(flip(permute(xtWaterWet,[2,1,3,4]),3),1);
        xtLipid    = flip(flip(permute(xtLipid,[2,1,3,4]),3),1);

        xtNuisance = xtWaterWet + xtLipid;
        xtAll      = xtMeta + xtMM + xtNuisance + noise;
        xtNuisance = xtNuisance(:,:,:,3:end);
    else
        xtAll      = xtMeta + xtMM + noise;
    end

    % discard the first two time points (acquisition delay)
    xtAll  = xtAll(:,:,:,3:end);
    xtMeta = xtMeta(:,:,:,3:end);
    xtMM   = xtMM(:,:,:,3:end);
    t      = t(3:end);

    % add baseline signal
    if baseline_on
        load([dataPath,SubjectID,'/',SubjectID,'_all_baselines.mat'],'baseline');
        xtBaseline = baseline_r*conj(flip(circshift(permute(baseline,[4,3,2,1]),-1,4),4));
        xtAll      = xtAll + xtBaseline;
    end

    brainMask  = sum(tissue_mapLr(:,:,:,1:3),4)>0.5;
    B0map      = B0mapLr;
    IrefHr     = Iref;
    Iref       = IrefLr;

    brainMask  = flip(flip(permute(brainMask,[2,1,3]),3),1);
    B0map      = flip(flip(permute(B0map,[2,1,3]),3),1);
    Iref       = flip(flip(permute(Iref,[2,1,3]),3),1);
    IrefHr     = flip(flip(permute(IrefHr,[2,1,3]),3),1);
    metaMap    = flip(flip(permute(metaMap,[2,1,3,4]),3),1);

    % save data
    varsBlind = {'Iref','IrefHr','t','brainMask','B0map','VtMeta','VtMM','hzpppm','ppmoff','xtAll'};
    switch partition
        case 'training'
            fileName = [dataPath,SubjectID,'/',SubjectID,'_all.mat'];
            vars     = [varsBlind,{'metaMap','xtMeta','xtNuisance'}];
        case 'testing1'
            if truth_on
                fileName = [dataPath,SubjectID,'/',SubjectID,'_all_truth.mat'];
                vars     = [varsBlind,{'metaMap','xtMeta','xtNuisance','xtMM','xtBaseline'}];
            else
                fileName = [dataPath,SubjectID,'/',SubjectID,'_all.mat'];
                vars     = varsBlind;
            end
        case 'testing2'
            if truth_on
                fileName = [dataPath,SubjectID,'/',SubjectID,'_all_truth.mat'];
                vars     = [varsBlind,{'metaMap','xtMeta','xtMM','xtBaseline'}];
            else
                fileName = [dataPath,SubjectID,'/',SubjectID,'_all.mat'];
                vars     = varsBlind;
            end
        otherwise
            error('Unknown partition: %s',partition);
    end
    save(fileName,'-v7.3',vars{:});

end
