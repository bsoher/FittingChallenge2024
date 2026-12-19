% load_nifti_mrs.m
% Ing. John T LaMaster, 2024; revised for the code release (header
% extension, frequency axis of the released files).
%
% DESCRIPTION:
% Loads a NIfTI-MRS file of the 2024 MRSI Challenge dataset. Returns the
% complex data array (x, y, z, t), the NIfTI header and the NIfTI-MRS header
% extension as a struct.
%
%   [data, header, ext] = load_nifti_mrs('TestSub2_mrs_fids_si_data.nii.gz');
%   [data, header, ext] = load_nifti_mrs('Sub5_mrs_fids_metabolites.nii.gz', true);
%
% With the second argument set to true, the spectrum of the centre voxel is
% plotted.
%
% Conventions of the released files: transmitter frequency 123.24 MHz, 0 Hz
% at 4.70 ppm, dwell time 0.83 ms, first sample at 1.66 ms. The NIfTI array
% is the MATLAB array of the .mat file with its first two dimensions swapped
% and the new second dimension and the slice dimension reversed.
%
% DEPENDENCIES:
% nii_tool.m of the dicm2nii toolbox (Xiangrui Li), in util/dicm2nii/ of
% this repository or from https://github.com/xiangruili/dicm2nii

function [data, header, ext] = load_nifti_mrs(path, display)
    if nargin < 2
        display = false;
    end
    if isempty(which('nii_tool'))
        addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'util', 'dicm2nii'));
    end

    % Load the NIfTI-MRS file; the data are complex
    nii    = nii_tool('load', path);
    data   = nii.img;
    header = nii.hdr;

    % Header extension (code 44) with the NIfTI-MRS fields
    ext = struct();
    if isfield(nii, 'ext')
        for ind = 1:numel(nii.ext)
            if nii.ext(ind).ecode == 44
                txt = char(nii.ext(ind).edata(:)');
                txt = txt(1:find(txt == '}', 1, 'last'));
                ext = jsondecode(txt);
            end
        end
    end

    if display
        dwell_time = double(header.pixdim(5));
        frequency  = ext.SpectrometerFrequency(1);
        ppm_centre   = 4.70;      % chemical shift at 0 Hz
        first_sample = 1.66e-3;   % time of the first sample in s

        sz  = size(data);
        ind = floor(sz(1:3)/2) + 1;
        fid = squeeze(data(ind(1),ind(2),ind(3),:));
        N   = numel(fid);

        freq = ((0:N-1).' - floor(N/2)) / (N*dwell_time);
        % remove the linear phase caused by the start of the sampling at 1.66 ms
        spectrum = fftshift(fft(fid)) .* exp(-2i*pi*freq*first_sample);
        ppm      = ppm_centre + freq / frequency;

        figure;
        plot(ppm, real(spectrum));
        set(gca, 'XDir', 'reverse');
        xlim([min(ppm), max(ppm)]);
        xlabel('ppm');
        ylabel('Intensity');
        title(sprintf('Real part of the spectrum, voxel (%d, %d, %d)', ind(1), ind(2), ind(3)));
    end
end
