
clearvars;


%% Read, Pool & Correct Data


% Not provided here due to very large size. Results of this cell are saved in .mat file (see below)



% % PathToData = '../DataAndResults/MichalsData/CopyFromMichal';
% PathToData = '../DataAndResults/MichalsData/New';
% 
% Tmp = dir(PathToData);
% IsDir = [Tmp.isdir];
% Tmp = {Tmp.name};
% 
% Tmp(~IsDir) = [];
% Tmp([1 2]) = [];
% 
% 
% TmpData = zeros([64 64 14 30]);
% for ii = 1:numel(Tmp)
%     Tmp2 = load([PathToData '/' Tmp{ii} '/maps/AllMaps.mat']); 
% 
%     TmpData(:,:,ii,1) = Tmp2.AllMaps.Masks.Normal;
% 
%     TmpData(:,:,ii,2) = Tmp2.AllMaps.Metabos.Normal(:,:,1,26); % tCho
%     TmpData(:,:,ii,3) = Tmp2.AllMaps.Metabos.Normal(:,:,1,27); % tNAA
%     TmpData(:,:,ii,4) = Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % tCr
%     
%     TmpData(:,:,ii,5) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,26); % tCho CRLB
%     TmpData(:,:,ii,6) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,27); % tNAA CRLB
%     TmpData(:,:,ii,7) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,28); % tCr CRLB
%     
%     TmpData(:,:,ii,8) = Tmp2.AllMaps.Extras.Normal(:,:,1,1); % FWHM
%     TmpData(:,:,ii,9) = Tmp2.AllMaps.Extras.Normal(:,:,1,2); % SNR
%     
%     TmpData(:,:,ii,10) = Tmp2.AllMaps.Metabos.Normal(:,:,1,9) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28);  % MM0_9_RatToCr
%     TmpData(:,:,ii,11) = Tmp2.AllMaps.Metabos.Normal(:,:,1,10) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % MM1_2_RatToCr
%     TmpData(:,:,ii,12) = Tmp2.AllMaps.Metabos.Normal(:,:,1,11) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % MM1_4_RatToCr
%     TmpData(:,:,ii,13) = Tmp2.AllMaps.Metabos.Normal(:,:,1,12) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % MM1_6_RatToCr
%     TmpData(:,:,ii,14) = Tmp2.AllMaps.Metabos.Normal(:,:,1,13) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % MM2_0_RatToCr
%     TmpData(:,:,ii,15) = Tmp2.AllMaps.Metabos.Normal(:,:,1,14) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % MM2_2_RatToCr
%     TmpData(:,:,ii,16) = Tmp2.AllMaps.Metabos.Normal(:,:,1,15) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % MM2_9_RatToCr
%     TmpData(:,:,ii,17) = Tmp2.AllMaps.Metabos.Normal(:,:,1,16) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % MM3_2_RatToCr
%     TmpData(:,:,ii,18) = Tmp2.AllMaps.Metabos.Normal(:,:,1,17) ./ Tmp2.AllMaps.Metabos.Normal(:,:,1,28); % MM3_7_RatToCr
%     
%     TmpData(:,:,ii,19) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,9);  % MM0_9 CRLB
%     TmpData(:,:,ii,20) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,10); % MM1_2 CRLB
%     TmpData(:,:,ii,21) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,11); % MM1_4 CRLB
%     TmpData(:,:,ii,22) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,12); % MM1_6 CRLB
%     TmpData(:,:,ii,23) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,13); % MM2_0 CRLB
%     TmpData(:,:,ii,24) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,14); % MM2_2 CRLB
%     TmpData(:,:,ii,25) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,15); % MM2_9 CRLB
%     TmpData(:,:,ii,26) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,16); % MM3_2 CRLB
%     TmpData(:,:,ii,27) = Tmp2.AllMaps.CRLBs.Normal(:,:,1,17); % MM3_7 CRLB    
%     
% end
% 
% 
% TmpData(isinf(TmpData)) = NaN;
% 
% % Permute to be consistent with ordering of xlsx file
% TmpData = TmpData(:,:,[1 2 3 7 8 9 10 11 12 13 14 4 5 6],:);
%     
%     
%     
% 
%     
% % Remove bad volunteers
% TmpData(:,:,1,2:end) = NaN;
% TmpData(:,:,6,2:end) = NaN;
% TmpData(:,:,10,2:end) = NaN;
% TmpData(:,:,11,2:end) = NaN;
% 
% 
% 
% 
% % Pool Data
% InData.Segs.GM = TmpData(:,:,:,28);
% InData.Segs.WM = TmpData(:,:,:,29);
% InData.Segs.CSF = TmpData(:,:,:,30);
% 
% InData.Metabos.tCho = TmpData(:,:,:,2);
% InData.Metabos.tNAA = TmpData(:,:,:,3);
% InData.Metabos.tCr = TmpData(:,:,:,4);
% 
% InData.MetaboCRLBs.tCho = TmpData(:,:,:,5);
% InData.MetaboCRLBs.tNAA = TmpData(:,:,:,6);
% InData.MetaboCRLBs.tCr = TmpData(:,:,:,7);
% 
% InData.MMs.MM0_91 = TmpData(:,:,:,10);
% InData.MMs.MM1_21 = TmpData(:,:,:,11);
% InData.MMs.MM1_43 = TmpData(:,:,:,12);
% InData.MMs.MM1_67 = TmpData(:,:,:,13);
% InData.MMs.MM2_04 = TmpData(:,:,:,14);
% InData.MMs.MM2_26 = TmpData(:,:,:,15);
% InData.MMs.MM2_99 = TmpData(:,:,:,16);
% InData.MMs.MM3_21 = TmpData(:,:,:,17);
% InData.MMs.MM3_77 = TmpData(:,:,:,18);
% 
% InData.MMsCRLBs.MM0_91 = TmpData(:,:,:,19);
% InData.MMsCRLBs.MM1_21 = TmpData(:,:,:,20);
% InData.MMsCRLBs.MM1_43 = TmpData(:,:,:,21);
% InData.MMsCRLBs.MM1_67 = TmpData(:,:,:,22);
% InData.MMsCRLBs.MM2_04 = TmpData(:,:,:,23);
% InData.MMsCRLBs.MM2_26 = TmpData(:,:,:,24);
% InData.MMsCRLBs.MM2_99 = TmpData(:,:,:,25);
% InData.MMsCRLBs.MM3_21 = TmpData(:,:,:,26);
% InData.MMsCRLBs.MM3_77 = TmpData(:,:,:,27);
% 
% InData.Extras.FWHM = TmpData(:,:,:,8);
% InData.Extras.SNR = TmpData(:,:,:,9);
% 
% InData.Masks.BrainMask = TmpData(:,:,:,1);
% InData.Masks.BrainMask(InData.Masks.BrainMask == 0) = NaN;
% 
% 
% 
% 
% 
% % Load Segmentations
% load('../DataAndResults/MichalsData/New/Segmentations.mat','Segmentations');
% InData.Segs = Segmentations; clear Segmentations
% 
% 
% 
% % Correct Vol 14
% % GM WM CSF maps are mixed up, and the brain mask is wrong for this volunteer
% Mask3 = read_RawFiles('/path/to/mpovazanResults/MRM_MM_param/Volunteers_sec_run/Vol12_MM_meas_noF/maps/mask3.raw',[64 64 1]);
% InData.Masks.BrainMask(:,:,14,1) = Mask3;    
% clear Mask3;
% 
% % GM WM CSF is mixed up for this volunteer  
% Bak = InData.Segs;
% InData.Segs.WM(:,:,14) = Bak.GM(:,:,14);
% InData.Segs.GM(:,:,14) = Bak.CSF(:,:,14);
% InData.Segs.CSF(:,:,14) = Bak.WM(:,:,14);
% clear Bak;



%% Load Data Instead of Reading it with Above Code

load('../DataAndResults/MMData_v2.mat','InData');


%% Calc & Apply QA Mask

Maskk = InData.MetaboCRLBs.tCho < 30 & InData.MetaboCRLBs.tNAA < 30 & InData.MetaboCRLBs.tCr < 30 & InData.Extras.FWHM < 25 & InData.Extras.SNR > 5 & InData.Masks.BrainMask > 0;
Maskk = double(Maskk);
Maskk(Maskk == 0) = NaN;
InData.Masks.QAMask = Maskk;
% InData.Masks.QAMask = ones(size(Maskk));
clear Maskk;


for CurField2 = transpose(fieldnames(InData.Segs))
    CurField = CurField2{1};
    InData.Segs.(CurField) = InData.Segs.(CurField)  .* InData.Masks.QAMask;
end

% Metabos
for CurField2 = transpose(fieldnames(InData.Metabos))
    CurField = CurField2{1};
    InData.Metabos.(CurField) = InData.Metabos.(CurField)  .* InData.Masks.QAMask;
end

% MMs
for CurField2 = transpose(fieldnames(InData.MMs))
    CurField = CurField2{1};
    InData.MMs.(CurField) = InData.MMs.(CurField)  .* InData.Masks.QAMask;
end

% SNR & FWHM
for CurField2 = transpose(fieldnames(InData.Extras))
    CurField = CurField2{1};
    InData.Extras.(CurField) = InData.Extras.(CurField)  .* InData.Masks.QAMask;
end



%% Remove Isolated Voxels with MM CRLBs > 900

ii = -1;
for CurMM2 = transpose(fieldnames(InData.MMs))
    ii = ii + 1;
    CurMM = CurMM2{1};
    
    for CurVol = 1:size(InData.MMsCRLBs.(CurMM),3)

        Tmp = InData.MMsCRLBs.(CurMM)(:,:,CurVol) > 900;
        Tmp = Tmp - bwareaopen(Tmp,5);   % At least 5 connected voxels necessary
        Tmp = double(Tmp); Tmp(Tmp == 1) = NaN; 
        Tmp(Tmp == 0) = 1;
        InData.Masks.MMCRLBMasks.(CurMM)(:,:,CurVol) = Tmp;
    end
    
    InData.MMs.(CurMM) = InData.MMs.(CurMM) .* InData.Masks.MMCRLBMasks.(CurMM);
    
end



%% Remove voxels with zeros

% for CurMM2 = transpose(fieldnames(InData.MMs))
%     CurMM = CurMM2{1};
%     
%     InData.MMs.(CurMM)(InData.MMs.(CurMM) == 0) = NaN;
%         
% end


%% Remove voxels where absolute CRLBs are too high


for CurMM2 = transpose(fieldnames(InData.MMs))
    CurMM = CurMM2{1};
    
    AbsCRLBs = InData.MMs.(CurMM) .* InData.MMsCRLBs.(CurMM)/100;

    for CurVol = 1:size(AbsCRLBs,3)
    
        CurMean = nanmean(reshape(InData.MMs.(CurMM)(:,:,CurVol),1,[]));
        AbsCRLBMask(:,:,CurVol) = AbsCRLBs(:,:,CurVol) > 0.5*CurMean;
        
    end
    InData.MMs.(CurMM)(AbsCRLBMask) = NaN;
end



%% Plots



% for CurSeg2 = transpose(fieldnames(InData.Segs))
%     CurSeg = CurSeg2{1};
%     ii = 0; 
%     figure;
%     for CurMM2 = transpose(fieldnames(InData.MMs))
% 
%         ii = ii+1;
%         CurMM = CurMM2{1};
% 
%         subplot(3,3,ii); 
%         scatter(InData.Segs.(CurSeg)(:),InData.MMs.(CurMM)(:)); title([CurSeg ' ' CurMM]);
%     end
% end
% 
% 
% for CurSeg2 = transpose(fieldnames(InData.Segs))
%     CurSeg = CurSeg2{1};
%     ii = 0; 
%     figure;
%     for CurMM2 = transpose(fieldnames(InData.MMs))
% 
%         ii = ii+1;
%         CurMM = CurMM2{1};
% 
%         subplot(3,3,ii); 
%         histogram(InData.MMs.(CurMM)(:),50); title([CurSeg ' ' CurMM]);
%     end
% end



%% Remove & Plot Outlier

for CurMM2 = transpose(fieldnames(InData.MMs))

    CurMM = CurMM2{1};
    Tmp2 = InData.MMs.(CurMM); Tmp2(Tmp2 == 0) = NaN;
    Med = nanmedian(Tmp2(:));
    Mad = mad(Tmp2(:));
    Tmp = Tmp2 > Med + 3*Mad;
    InData.OutliersMask.(CurMM) = ones(size(InData.MMs.(CurMM)));
    InData.OutliersMask.(CurMM)(Tmp) = NaN;
    

end

% Plot
for CurSeg2 = transpose(fieldnames(InData.Segs))
    CurSeg = CurSeg2{1};
    ii = 0; 
    figure;
    for CurMM2 = transpose(fieldnames(InData.MMs))

        ii = ii+1;
        CurMM = CurMM2{1};

        subplot(3,3,ii); 
        scatter(InData.Segs.(CurSeg)(:),InData.MMs.(CurMM)(:));
        hold on;
        scatter(InData.Segs.(CurSeg)(isnan(InData.OutliersMask.(CurMM))),InData.MMs.(CurMM)(isnan(InData.OutliersMask.(CurMM))),'r'); title([CurSeg ' ' CurMM]);        
        hold off;
    end
end

for CurMM2 = transpose(fieldnames(InData.MMs))
    CurMM = CurMM2{1};
%     InData.MMs.(CurMM) = InData.MMs.(CurMM) .* InData.OutliersMask.(CurMM);
end


%% Calc Means

GMWMCSFThresholds = 0.7;

SegMask.GM = double(InData.Segs.GM >= GMWMCSFThresholds);
SegMask.WM = double(InData.Segs.WM >= GMWMCSFThresholds);
SegMask.CSF = double(InData.Segs.CSF >= GMWMCSFThresholds);

SegMask.GM(SegMask.GM == 0) = NaN;
SegMask.WM(SegMask.WM == 0) = NaN;
SegMask.CSF(SegMask.CSF == 0) = NaN;



FinalResults(:,1) = {'','MM0_91_RatTotCr','MM1_21_RatTotCr','MM1_43_RatTotCr','MM1_67_RatTotCr','MM2_04_RatTotCr','MM2_26_RatTotCr','MM2_99_RatTotCr','MM3_21_RatTotCr','MM3_77_RatTotCr'};
FinalResults(1,2:5) = {'GM';'WM';'CSF';'RatioGMOverWM'};

MMNames = fieldnames(InData.MMs);
MaskNames = fieldnames(SegMask);
for CurMM2 = 1:numel(MMNames)
    CurMM = MMNames{CurMM2};
    for CurSeg2 = 1:numel(MaskNames)
        CurSeg = MaskNames{CurSeg2};
        FinalResults{CurMM2+1,CurSeg2+1} = nanmean(InData.MMs.(CurMM)(:) .* SegMask.(CurSeg)(:));
    end
    FinalResults{CurMM2+1,end} = FinalResults{CurMM2+1,2}/FinalResults{CurMM2+1,3};
end


%% Correct Values 
% CSF is not trustworthy, only consists of a few voxels
% And MM1_21, MM1_43 and MM1_67 have so little signal that we assume that they should have no contrast between GM and WM

% CSF
FinalResults(2:end,4) = {NaN};


% MM1_21, MM1_43 and MM1_67
FinalResults{3,2} = mean([FinalResults{3,2},FinalResults{3,3}]);
FinalResults{3,3} = FinalResults{3,2};
FinalResults{3,end} = 1;

FinalResults{4,2} = mean([FinalResults{4,2},FinalResults{4,3}]);
FinalResults{4,3} = FinalResults{4,2};
FinalResults{4,end} = 1;


FinalResults{5,2} = mean([FinalResults{5,2},FinalResults{5,3}]);
FinalResults{5,3} = FinalResults{5,2};
FinalResults{5,end} = 1;



%%

FinalResults


