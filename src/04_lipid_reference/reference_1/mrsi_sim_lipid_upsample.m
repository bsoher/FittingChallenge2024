%% Extract the lipid signal of the in vivo measurement and resample it in time
%
% Step 1 of the preparation of lipid reference 1 (training data, TestSub1 to
% TestSub4). Input is the reconstructed high-resolution FID-EPSI measurement
% without water and lipid suppression. The lipid signal is separated from
% water with a subspace-based nuisance-signal estimation (nsRm3D), corrected
% for B0 inhomogeneity and interpolated onto the raster of the simulation
% (386 points, 0.83 ms).
%
% Needs the in vivo data and the function nsRm3D of the SPICE processing
% library, neither of which is included in this repository.
clear all;
close all;
clc;

addpath('../..'); setPath;
donorPath = [dataPath,'lipid_reference_1/'];   % processed data of the in vivo measurement (not released)

%% load data
fileNameD2     = [donorPath, 'preparedDataD2Hr.mat'];
fileNameD2Nsrm = [donorPath, 'spice_nsrm_nosupp.mat'];
load(fileNameD2, 'brainMaskD2Hr', 'waterMaskD2Hr', 'lipMaskD2Hr', 'tD2', 'D2Info', ...
                 'anatRefD2Hr','B0MapD2Hr','tissueSegD2Hr');
load(fileNameD2Nsrm,'xtD2HrResLn');

%% processing
dim_high    = size(xtD2HrResLn);
xfD2HrResLn = mfft1d(xtD2HrResLn,[],4);
ImLipHr     = sum(abs(xfD2HrResLn),4);
ImLipHr     = ImLipHr.*lipMaskD2Hr;
ImLipHr     = ImLipHr./(max(ImLipHr(:)));
tmask       = ImLipHr > 0.05;
ImLipHr     = ImLipHr.*tmask;
B0map       = B0MapD2Hr;
xtD2HrResLn = xtD2HrResLn.*reshape(exp(-1i*2*pi*B0map(:)*tD2),dim_high);
xtD2HrResLn = xtD2HrResLn.*repmat(tmask,[1,1,1,size(xtD2HrResLn,4)]);

%% upsampling
xtD2HrResLnUp = zeros([dim_high(1:3),dim_high(4)*2]);
xtD2HrResLnUp(:,:,:,1:2:end) = xtD2HrResLn;

% remove aliasing spectrum
optWat               = struct('fSel2', [-120, 600], 'minT2', -1e6);
optLip               = struct('fSel2', [-600, -150], 'minT2', -1e6);
optMeta.fSel2        = [80, 81];
optOther             = [];
selParams            = struct('dt', (tD2(2)-tD2(1))/2, 'n', 15);
selParams.signalType = 'lipid';
selParams.NtEcho     = 0;
tic;
xtD2HrResLnUpL = nsRm3D(xtD2HrResLnUp, tmask, zeros(dim_high(1:3)), selParams, ...
                        optWat, optLip, optMeta, optOther, 1);
toc;

% interpolation
dt = 830*1e-6;
Nt = 386;
t  = (0:Nt-1)*dt;
tt = (0:dim_high(4)*2-1)*(tD2(2) - tD2(1))/2;

xtD2HrResLnInterp = zeros([dim_high(1:3),Nt]);
tic;
for indz = 1:dim_high(3)
     for indx = 1:dim_high(2)
          for indy = 1:dim_high(1)
              if (tmask(indy,indx,indz))
                   temp = xtD2HrResLnUpL(indy,indx,indz,:);
                   temp_interp = interp1(tt,real(temp(:)),t(:),'linear',0) + ...
                                 1i*interp1(tt,imag(temp(:)),t(:),'linear',0);
                   xtD2HrResLnInterp(indy,indx,indz,:) = temp_interp;
              end
          end
     end
end
toc,

% final clean
optWat               = struct('fSel2', [-120, 600], 'minT2', -1e6);
optLip               = struct('fSel2', [-600, -200], 'maxT2', 200);
optMeta.fSel2        = [80, 81];
optOther             = [];
selParams            = struct('dt', dt, 'n', 15);
selParams.signalType = 'lipid';
selParams.NtEcho     = 0;

tic;
xtD2HrResLnInterpL = nsRm3D(xtD2HrResLnInterp, tmask, B0map, selParams, ...
                            optWat, optLip, optMeta, optOther, 1);
toc;

% additional mask
temp  = abs(xtD2HrResLnInterpL(:,:,:,1));
temp  = temp./max(temp(:));
tmask = temp<0.03;

xtD2HrResLnInterpL = xtD2HrResLnInterpL.*repmat(tmask,[1,1,1,size(xtD2HrResLnInterpL,4)]);

% 
save([donorPath,'example_lipid_new.mat'],'-v7.3','xtD2HrResLnInterpL','xtD2HrResLnUpL');
