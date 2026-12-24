%% Read
clearvars

ProcPath = '../DataAndResults/BasisSet_MMComponents/MM_AMARES_phased';

MMFiles = dir(fullfile(ProcPath,'*.txt'));
MMFiles = {MMFiles.name};


for ii = 1:numel(MMFiles)
    Test = importdata([ProcPath '/' MMFiles{ii}]);
    MMFIDsOfBasisSetComp.(MMFiles{ii}(1:end-4)) = Test.data(:,1) - 1i*Test.data(:,2);

    if(~isempty(regexpi(MMFiles{ii},'MM_')))
        MMFIDsOfBasisSetComp.(MMFiles{ii}(1:end-4)) = (MMFIDsOfBasisSetComp.(MMFiles{ii}(1:end-4)))/1000; 
    end
    
end

Key = 'PointsInDataset: ';
Tmp = ~cellfun(@isempty,strfind(Test.textdata,Key)); Tmp = Test.textdata{Tmp}; Tmp = Tmp(numel(Key)+1:end);
Par.vecSize = sscanf(Tmp, '%g', 1);

Key = 'SamplingInterval: ';
Tmp = ~cellfun(@isempty,strfind(Test.textdata,Key)); Tmp = Test.textdata{Tmp}; Tmp = Tmp(numel(Key)+1:end);
Par.SpecDt = sscanf(Tmp, '%g', 1)/1000;

Key = 'TransmitterFrequency: ';
Tmp = ~cellfun(@isempty,strfind(Test.textdata,Key)); Tmp = Test.textdata{Tmp}; Tmp = Tmp(numel(Key)+1:end);
Par.LarmorFreq = sscanf(Tmp, '%g', 1);


%% Shift

ppm = compute_chemshift_vector(Par.LarmorFreq,Par.SpecDt,Par.vecSize);
dTOrig = 8.0389e-05; 
TOrig = 0:dTOrig:(dTOrig*32767);

% ShiftsInPPM = [-0.09 -0.07 -0.06 -0.08 -0.1 -0.09 -0.07 -0.11 -0.31];
ShiftsInPPM = [0 -0.0413 -0.021 -0.004 -0.029 -0.035 -0.04 -0.018 -0.048 -0.239];

DeltaPhi = ShiftsInPPM*2*pi*Par.LarmorFreq/1E6;
MMNames = fieldnames(MMFIDsOfBasisSetComp);


figure; hold on;
for ii = 1:numel(MMFiles)
    CurMMName = MMNames{ii};
    plot(ppm,real(fftshift(fft(MMFIDsOfBasisSetComp.(CurMMName)))))
end
hold off
xlim([0 4.2])
legend(MMNames)

for ii = 1:numel(MMFiles)
    CurMMName = MMNames{ii};
    MMFIDsOfBasisSetComp.(CurMMName) = MMFIDsOfBasisSetComp.(CurMMName) .* exp(-1i*transpose(DeltaPhi(ii)*TOrig));
end

figure; hold on;
for ii = 1:numel(MMFiles)
    CurMMName = MMNames{ii};
    plot(ppm,real(fftshift(fft(MMFIDsOfBasisSetComp.(CurMMName)))))
end
hold off
xlim([0 4.2])
legend(MMNames)


%% save


save('../DataAndResults/BasisSet_MMComponents/MMResults_v5_2.mat','Par','MMFIDsOfBasisSetComp','ppm','-append');

MMNames = fieldnames(MMFIDsOfBasisSetComp);
for ii = 1:numel(MMFiles)
    
    CurMMName = MMNames{ii};
    
    OutPath = ['../DataAndResults/BasisSet_MMComponents/' CurMMName '.nii'];
    io_WriteMRSNiftiFile(MMFIDsOfBasisSetComp.(CurMMName),Par,OutPath);
    
%     nii = nii_tool('init', reshape(MMFIDsOfBasisSetComp.(CurMMName),[1 1 1 numel(MMFIDsOfBasisSetComp.(CurMMName))]));
%     nii.hdr.pixdim = [1 1 1 Par.SpecDt 0 0];
%     myEdata  = '{"SpectrometerFrequency":[123.24, ], "ResonantNucleus":["1H", ]}';
%     nii.ext.ecode = 44;
%     nii.ext.edata = myEdata;
%     nii_tool('save', nii, ['Results/v3/' CurMMName '.nii'])
    
end



