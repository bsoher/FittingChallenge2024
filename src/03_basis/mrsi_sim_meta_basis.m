%% Prepare the metabolite and macromolecular basis functions
% Created by Chao Ma
%
% Reads the high-resolution metabolite basis functions (basis_3T/, simulated
% with Vespa) and the macromolecular components (macromolecules/), normalizes
% them, interpolates them onto the acquisition raster (386 points, 0.83 ms)
% and stores them in <commonPath>/meta_mm_basis.mat. The file is part of this
% repository.
%
% hzpppm and ppmoff below are the values that were used. They only select the
% 3.8 to 4.1 ppm window for the normalization and are stored with the basis
% functions. The correct values are 123.24 Hz/ppm and 4.70 ppm, which are
% the values in the released files (see README, "Frequency axis").

clear all; 
clc;

addpath('..'); setPath;

%% Load data
% load metabolite basis functions
basisPath = './basis_3T/';
nii       = nii_tool('load', [basisPath,'basis_metab_hires_workshop2024_NAA.nii']);
NtHr      = nii.hdr.dim(5);
dtHr      = nii.hdr.pixdim(5);
BWHr      = 1/dtHr;
fHr       = linspace(-BWHr/2,BWHr/2,NtHr);
tHr       = (0:NtHr-1)*dtHr;

meta_names = {'Asp';'GABA';'Gln';'Glu';'Lac';'Lac41';'NAA';'NAAG';'PE';'PE40';'Tau';'mIns';'sIno';'tCho';'tCr';'tCr39'};
Nm         = length(meta_names);
VtMetaHr   = zeros([Nm,NtHr]);

for indm = 1:Nm
    nii = nii_tool('load', [basisPath,'basis_metab_hires_workshop2024_',meta_names{indm},'.nii']);
    VtMetaHr(indm,:) = squeeze(conj(nii.img));
end

tmax     = max(abs(VtMetaHr(Nm,:)));
VtMetaHr = VtMetaHr./tmax;

% macromolecular signals
basisPath2 = './macromolecules/';
mm_names   = {'MM_0_9';'MM_1_21';'MM_1_43';'MM_1_67';'MM_2_04';'MM_2_26';'MM_2_99';'MM_3_21';'MM_3_77';'Cr_Damp190'};

Nmm       = length(mm_names);
VtMMHr    = zeros([Nmm,NtHr]);
for indm = 1:Nmm
    nii = nii_tool('load', [basisPath2,mm_names{indm},'.nii']);
    VtMMHr(indm,:) = squeeze(nii.img);
end

% normalize amplitude
fHr    = linspace(-BWHr/2,BWHr/2,NtHr);
hzpppm = 127.732434;
ppmoff = 4.65;
ppmHr  = fHr./hzpppm + ppmoff;

temp         = VtMetaHr(Nm,:).*exp(-tHr./(300*1e-3));
tempf        = mfft1d(temp,[],2);
ppm_cr_ind   = find((ppmHr>3.8) & (ppmHr<4.1));
tmax_Vt_cr39 = max(real(tempf(ppm_cr_ind)));

temp           = VtMMHr(Nmm,:);
tempf          = mfft1d(temp,[],2);
tmax_VtMM_cr39 = max(real(tempf(1,ppm_cr_ind)));
VtMMHr         = VtMMHr./tmax_VtMM_cr39.*tmax_Vt_cr39;

% interpolation
Nt = 386;
dt = 830*1e-6;
t  = (0:Nt-1)*dt;
Nt = length(t);
VtMeta = zeros([Nm,Nt]);
for indm = 1:Nm
    VtMeta(indm,:) = interp1(tHr,real(VtMetaHr(indm,:)),t) + 1i*interp1(tHr,imag(VtMetaHr(indm,:)),t);
end

VtMM = zeros([Nmm,Nt]);
for indm = 1:Nmm
    VtMM(indm,:) = interp1(tHr,real(VtMMHr(indm,:)),t) + 1i*interp1(tHr,imag(VtMMHr(indm,:)),t);
end

% save data
save([commonPath,'meta_mm_basis.mat'],'VtMetaHr','VtMMHr','dtHr','VtMeta','VtMM','dt','hzpppm','ppmoff');
