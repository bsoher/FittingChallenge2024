%% Extract the lipid signal of the in vivo measurement at high spatial resolution
%
% Step 1 of the preparation of lipid reference 2 (TestSub5). Input is an
% in vivo FID-EPSI measurement without water and lipid suppression. The lipid
% signal is separated from water (nsRm3D), its spatial support is estimated,
% and a projection-onto-convex-sets reconstruction (mpocs3d) extrapolates it
% to the 128 x 128 x 64 grid.
%
% Needs the in vivo data and the functions nsRm3D and mpocs3d of the SPICE
% processing library, neither of which is included in this repository.
clear all;
close all;
clc;

addpath('../..'); setPath;
donorPath = [dataPath,'lipid_reference_2/'];   % processed data of the in vivo measurement (not released)
fileNameD2     = [donorPath,'preparedDataD2_nosupp.mat'];
fileNameD2Nsrm = [donorPath,'testing_lipid_temp.mat'];

%% 0. load data
load(fileNameD2,'ktData','D2Info','ImGreAll','tD2','B0MapD2');
load(fileNameD2,'brainMaskD2','waterMaskD2','lipMaskD2','anatRefD2');
b0mapD2  = B0MapD2;
xtD2Data = mifft3d(ktData);
dim_D2   = size(xtD2Data);
temp     = xtD2Data(:,:,:,end).*(~waterMaskD2);
nstdD2   = std(temp(:));

%% 1. POCS reconstruction
% estimate the spatial support of the lipid signal
% extract lipid signal
optWat        = struct('fSel2',[-180,400], 'minT2', -1e6);
optLip        = struct('fSel2',[-550,-200], 'minT2', -1e6);
optMeta.fSel2 = [450.1,450.2];
optOther      = [];
dt_D2         = tD2(2) - tD2(1);
selParams     = struct('dt',dt_D2,'n',50,'signalType','lipid','NtEcho',0);
tic;
xtD2DataL     = nsRm3D(xtD2Data, lipMaskD2, b0mapD2, selParams, optWat, optLip, optMeta, optOther, 1);
toc,
                               
%% B0 inhomogeneity correction
B0Corr     = exp(-1i*2*pi*b0mapD2(:)*(tD2(:)'));
txtD2DataL = reshape(xtD2DataL,[],dim_D2(4)).*B0Corr;
txtD2DataL = reshape(txtD2DataL,dim_D2);
    
% estimate lipid mask
freqs_epsi  = (-dim_D2(4)/2:dim_D2(4)/2-1)/(tD2(2)-tD2(1))/dim_D2(4);
lipid_index = find((freqs_epsi>-500)&(freqs_epsi<-250));
txfD2DataL  = mfft1d(txtD2DataL,[],4);
lipidIm     = sum(abs(txfD2DataL(:,:,:,lipid_index)),4);
lipidImHr   = imresize3d(lipidIm,[128,128,64]);
lipidImHr   = lipidImHr./max(lipidImHr(:));
lipMaskHr   = abs(lipidImHr)>0.2;

lipMaskHr(:,:,1:3)       = 0;
lipMaskHr(:,:,end-2:end) = 0;

%% pocs for lipid signal removal
opt = struct('MaxIter',1);
tic;
xtLipPocsHr = mpocs3d(xtD2DataL,lipMaskHr,opt);
toc,

% remove the water signal in the lipid mask
optWat        = struct('fSel2',[-180,400], 'minT2', -1e6);
optLip        = struct('fSel2',[-550,-200], 'minT2', -1e6);
optMeta.fSel2 = [450.1,450.2];
optOther      = [];
dt_D2         = tD2(2) - tD2(1);
selParams     = struct('dt',dt_D2,'n',50,'signalType','lipid','NtEcho',0);
b0mapHr       = imresize3d(b0mapD2,size(lipMaskHr));
xtLipPocsHrL  = nsRm3D(xtLipPocsHr, lipMaskHr, b0mapHr, selParams, optWat, optLip, optMeta, optOther, 1);

xfLipid      = mfft1d(xtLipPocsHrL,[],4);
temp         = sum(abs(xfLipid),4);
temp         = temp./max(temp(:));
tmask        = temp<0.001;
xtLipPocsHrL = xtLipPocsHrL.*repmat(tmask,[1,1,1,dim_D2(4)]);

% save data
disp('Saving the POCS reconstructed lipid signal');
save(fileNameD2Nsrm,'-v7.3','xtLipPocsHrL','lipMaskHr','b0mapHr');
