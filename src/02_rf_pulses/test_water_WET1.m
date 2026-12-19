%% Water suppression look-up table
% Chao Ma
%
% Bloch simulation of the water suppression pulse (Gaussian, 50 Hz bandwidth,
% 94.5 degree flip angle, 110 ms before the excitation). The longitudinal
% magnetization before the excitation pulse is tabulated as a function of the
% position along the slab, the frequency offset and T1, and stored in
% <commonPath>/wet1_suppression.mat (280 MB, distributed via Zenodo).

clc
clear all;
close all;

gammabar = 4257.6;                       % gyromagnetic ratio(Hz/Gauss)

% set path
addpath('..'); setPath;

%% Setup RF pulse parameters
% 50 Hz Gaussian pulse with a duration of 17.9 ms
load([libPath,'rf/gauss_50.mat']);
dt = 1e-6;      % sampling period for the default 50 Hz bandwidth
BW = 50;        % desired bandwidth
dt = dt*(50/BW);
Nt = length(gauss_pulse); 

% Ogg: 94.5
FA   = 94.5*pi/180; % flip angle
A    = FA/(sum(gauss_pulse)*dt*gammabar*2*pi); % amplitude in Gauss
rf_1 = A*gauss_pulse; % RF waveform

% delay
tau  = 110*1e-3; % 110 ms delay

% Bloch equation simulation: Rotation by different RF pulses
t    = (0:Nt-1)*dt;
z    = linspace(-5,5,1001); % artifical 1D imaging object of length 10 cm
z    = z(:);
NB0  = length(z);
A_Gz = 2*500/2/5/gammabar;  % Gradient to create a +/- 500 Hz bandwidth
gz   = A_Gz*ones(1,Nt);

% RF pulse 1
[aRf_1,bRf_1] = bloch(rf_1,gz,z,gammabar,dt);

% Calculate the suppression effects of the WET pulse
T1    = (10:5:5000)*1e-3;
B0    = A_Gz*z*gammabar;
NT1   = length(T1);

%% load RF pulse excitation profile
load([commonPath,'slr40_8k.mat'],'aZ','bZ','gammabar','z');
Nz       = 64;
zz       = linspace(-6.4,6.4,Nz);
aZzz     = interp1(z,aZ,zz,'linear');
bZzz     = interp1(z,bZ,zz,'linear');
cos_beta = 1-2.*abs(bZzz).^2;

MzWet = zeros(Nz,NB0,NT1);
Mz0   = 1;
TR    = 450*1e-3;

tic;
for indz = 1:Nz
    for indB0 = 1:NB0
        for indT1 = 1:NT1
            E1TR      = exp(-TR/T1(indT1));
            E1TRtau   = exp(-(TR-tau)/T1(indT1));
            E1tau     = exp(-tau./T1(indT1));
            cos_alpha = (1 - 2.*abs(bRf_1(indB0)).^2);
            % 
            Mzss = (1-E1TR*cos_beta(indz) - (1-cos_beta(indz))*E1TRtau)...
                    /(1-E1TR*cos_beta(indz)*cos_alpha*Mz0);

            % Mz after the first suppression pulse
            Mz1 = (1-E1tau)*Mz0 + E1tau*cos_alpha*Mzss;

            MzWet(indz,indB0,indT1) = Mz1;
        end
    end
end
toc,

%%
figure;
plot(B0,squeeze(MzWet(33,:,240)));
hold on;
plot(B0,squeeze(MzWet(64,:,240)),'-.r');

%% Save data
save([commonPath,'wet1_suppression.mat'],'MzWet','T1','B0','aZzz', 'bZzz', 'zz');
