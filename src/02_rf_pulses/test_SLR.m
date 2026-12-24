%% SLR pulse design
% Chao Ma
%
% Designs the slab-selective excitation pulse (40 degree flip angle, 9.6 cm
% slab, 1 ms) and stores its Cayley-Klein parameters along the slab direction
% in <commonPath>/slr40_8k.mat. The file is part of this repository.
%
% Needs the functions rfslr (SLR pulse design) and rab (composition of two
% rotations), which are not included in this repository.

clear all;
close all;
clc;

gammabar = 4257.6;         % gyromagnetic ratio(Hz/Gauss)
addpath('..'); setPath;
fignum = 500;

%% Setup the desired excitation pattern
Lz   = 40;                 % length of the imaging object: cm
dz   = Lz/5000;
zOff = 0*1e-3;             % offset in z direction
Wz   = 9.6;                % slice width: cm
z    = (-Lz/2):(dz):(Lz/2-dz);
Nz   = length(z);
fa   = 40*pi/180;          % flip angle

%% Setup RF pulse parameters
T    = 1e-3;                    % pulse length(s)
NL   = 4;                       % side lobes on the left(including half of the main lobe)
NR   = 4;                       % side lobes on the right(including half of the main lobe)
t0   = T/(NL+NR);               % time of first zero cross point(s)
A_Gz = 1/t0/gammabar/Wz;        % amplitude of the slice gradient(G)
Fc   = A_Gz*gammabar*Lz/2;
Fsam = 2*Fc;                    % sampling frequency
dt   = 1/Fsam;                  % sampling period
Nt   = round(T/dt)+1;           % # of samples

% determine the transition width due to the formulation in Pauly's
% paper(91)
deltape           = 0.001;      % ripple in the passband
deltase           = 0.05;       % ripple in the stopband
slrpara           = [];
slrpara.BW        = Wz/Lz;
slrpara.deltape   = deltape;
slrpara.deltase   = deltase;
slrpara.fa        = fa;
slrpara.N         = Nt;
slrpara.phaseType = 'linear';
slrpara.pulseType = 'ex';
slrpara.gammabar  = gammabar;
slrpara.dt        = dt;
slrpara.method    = 'continuous';

% SLR RF pulse design
[Azc, Bzc, B1Wf, Fp, Fs] = rfslr(slrpara);

%% Bloch equation simulation
% Calculate the rotation of the RF pulse
t           = (0:Nt-1)*dt;
rf          = B1Wf(:);
gz          = A_Gz*ones(1,Nt);
z           = z(:);
[aZRf,bZRf] = bloch(rf,gz,z,gammabar,dt);

% rephase
aZRe = exp(-1i*(2*pi*gammabar*A_Gz*dt)*z*1.005*Nt/4);
bZRe = zeros(Nz,1);

% Overall rotation
[aZ,bZ] = rab(aZRf,bZRf,aZRe,bZRe);
[aZ,bZ] = rab(aZRe,bZRe,aZ,bZ);

% Calculate the magnetization vector
mxyZ = 2.*conj(aZ).*bZ;
mzZ  = 1 - 2.*abs(bZ).^2;

% Display
temp = find(z<Fp*Lz);
indp = temp(end);

temp = find(z>Fs*Lz);
inds = temp(1);

figure(fignum);
plot(z,real(mxyZ),'LineWidth',2); hold on;
plot(z,imag(mxyZ),'r','LineWidth',2);
fignum = fignum + 1;

figure(fignum);
plot(z,abs(mxyZ),'LineWidth',2); hold on;
plot(z(indp),abs(mxyZ(indp)),'xr','MarkerSize',16,'LineWidth',2)
plot(z(inds),abs(mxyZ(inds)),'xr','MarkerSize',16,'LineWidth',2)
fignum = fignum + 1;

%% save data
save([commonPath,'slr40_8k.mat'],'aZ','bZ','A_Gz','gammabar','z','Wz','dz');
