%%
clearvars

Path = '../SubStepX_FindOutInVivoMMFWHMs/01_3T_SSL_1storcorr_2015-10-31';
load([Path '/CombinedCSI.mat'])
load([Path '/maps/AllMaps.mat'])

size_csi = size(csi);

%% Initialize

PPMOfMetabos.Cr = 3.027;
PPMOfMetabos.PCr = 3.029;

PPMOfMetabos.MM_0_9 = 0.9;
PPMOfMetabos.MM_1_21 = 1.21;
PPMOfMetabos.MM_1_43 = 1.43;
PPMOfMetabos.MM_1_67 = 1.67;
PPMOfMetabos.MM_2_04 = 2.04;
PPMOfMetabos.MM_2_26 = 2.26;
PPMOfMetabos.MM_2_99 = 2.99;
PPMOfMetabos.MM_3_21 = 3.21;
PPMOfMetabos.MM_3_77 = 3.77;

MetNames = fieldnames(PPMOfMetabos); 
% BasisSetNames = {'Cr','PCr','MM_0_9','MM_2_0','MM_2_2','MM_2_9','MM_3_2','MM_3_7'};
BasisSetNames = {'Cr','PCr','MM_0_9','MM_1_2','MM_1_4','MM_1_6','MM_2_0','MM_2_2','MM_2_9','MM_3_2','MM_3_7'};

for jj = 1:numel(MetNames)
    CurMetName = MetNames{jj};
    FWHMInVivo.(CurMetName) = NaN(size_csi(1:3));
end

Tmp = dir([Path '/CoordFiles/*.coord']);

FileNames = {Tmp.name};

%% Find Indices In CRLB Maps
for ii = 1:numel(BasisSetNames)
    CurName = MetNames{ii};
    IndexInCRLBMap.(CurName) = find(strcmpi(AllMaps.CRLBs.Title,BasisSetNames{ii}));
end






%% Loop over all maps
for ii = 1:numel(FileNames)

    % find x y z
    xx = regexp(FileNames{ii},'_x[0-9]*_','match');
    xx = str2double(regexp(xx{1},'[0-9]*','match'));
    yy = regexp(FileNames{ii},'_y[0-9]*_','match');
    yy = str2double(regexp(yy{1},'[0-9]*','match'));    
    zz = regexp(FileNames{ii},'_z[0-9]*\.','match');
    zz = str2double(regexp(zz{1},'[0-9]*','match'));    
    
    
    % Read Coord File
    coord_file = sprintf('%s/CoordFiles/%s', Path, FileNames{ii});
    CurCoordData = read_coord_file(coord_file);

    if(~isfield(CurCoordData,'Metabos'))
        continue;
    end
    
    % Loop over all Metabolites
    for jj = 1:numel(MetNames)
        CurMetName = MetNames{jj};
        
        if(AllMaps.CRLBs.Normal(xx,yy,zz,IndexInCRLBMap.(CurMetName)) > 40)
            continue;
        end

        
        CurSpec = 0;
%         if(strcmpi(CurMetName, 'tCr'))
%             if(isfield(CurCoordData.Metabos,'Cr'))
%                 CurSpec = CurCoordData.Metabos.Cr;
%             end
%             if(isfield(CurCoordData.Metabos,'PCr'))
%                 CurSpec = CurSpec + CurCoordData.Metabos.PCr;
%             end        
%         else
            if(isfield(CurCoordData.Metabos,BasisSetNames{jj}))
                CurSpec = CurCoordData.Metabos.(BasisSetNames{jj});
            end
%         end
        
        if(numel(CurSpec) == 1)
            continue;
        end
        
        % Calc FWHMInVivo
        FWHMInVivo.(CurMetName)(xx,yy,zz) = Par.CSI.LarmorFreq/1E6*fwhm_v2(CurCoordData.ppm_points,CurSpec,[PPMOfMetabos.(CurMetName)+0.35 PPMOfMetabos.(CurMetName)-0.35 ]);
        
    end
    
    

end

FWHMInVivo.CrPCrMean = nanmean(cat(3,FWHMInVivo.Cr,FWHMInVivo.PCr),3);
clear CurMM CurName CurSpec CurCoordData coord_file ii jj NoiseScalingMatrix_spectral NoiseScalingMatrix_time tmp_dir WaterRefState xx yy zz FileNames Tmp TmpCr TmpMM
out_dir

% %%
% figure;
% for jj = 2:numel(MetNames)
%     CurMM = MetNames{jj}
%     
%     if(jj==2)
%         maskk = FWHMInVivo.Cr > 0 & FWHMInVivo.(CurMM) > 0 & ~isnan(FWHMInVivo.Cr) & ~isnan(FWHMInVivo.(CurMM));
%         TmpCr = FWHMInVivo.Cr .* maskk;
%         TmpMM = FWHMInVivo.(CurMM) .* maskk;        
%     else
%         maskk = FWHMInVivo.CrPCrMean > 0 & FWHMInVivo.(CurMM) > 0 & ~isnan(FWHMInVivo.CrPCrMean) & ~isnan(FWHMInVivo.(CurMM));
%         TmpCr = FWHMInVivo.CrPCrMean .* maskk;
%         TmpMM = FWHMInVivo.(CurMM) .* maskk;
%     end
% 
%     subplot(3,3,jj-1);
%     scatter(TmpCr(:),TmpMM(:))
%     if(jj==2)
%         title([CurMM ' vs Cr FWHMInVivo'])        
%     else
%         title([CurMM ' vs CrPCrMean FWHMInVivo'])
%     end
%     
% end

%%
figure; 
for jj = 2:numel(MetNames)
    subplot(4,3,jj-1);
    CurMM = MetNames{jj};
    
    if(jj==2)
        maskk = FWHMInVivo.Cr > 0 & FWHMInVivo.(CurMM) > 0 & ~isnan(FWHMInVivo.Cr) & ~isnan(FWHMInVivo.(CurMM));
        TmpCr = FWHMInVivo.Cr .* maskk;
        TmpMM = FWHMInVivo.(CurMM) .* maskk;        
    else
        maskk = FWHMInVivo.CrPCrMean > 0 & FWHMInVivo.(CurMM) > 0 & ~isnan(FWHMInVivo.CrPCrMean) & ~isnan(FWHMInVivo.(CurMM));
        TmpCr = FWHMInVivo.CrPCrMean .* maskk;
        TmpMM = FWHMInVivo.(CurMM) .* maskk;
    end
    

    if(all(isnan(maskk) | maskk == 0))
        if(jj==2)
            title([CurMM ' vs Cr FWHMInVivo'])        
        else
            title([CurMM ' vs CrPCrMean FWHMInVivo'])
        end
        FWHMInVivoOfMMFWHMAt0HzCrFWHM.(CurMM) = NaN;
        continue;
    end
    LinFits = fitlm(TmpCr(maskk),TmpMM(maskk));
    LinFits.plot

    if(jj==2)
        title([CurMM ' vs Cr FWHMInVivo'])        
    else
        title([CurMM ' vs CrPCrMean FWHMInVivo'])
    end
    
    
    
    FWHMInVivoOfMMFWHMAt0HzCrFWHM.(CurMM) = LinFits.Coefficients{1,1};
    

end

clear CurMM CurName CurSpec CurCoordData coord_file ii jj NoiseScalingMatrix_spectral NoiseScalingMatrix_time tmp_dir WaterRefState xx yy zz FileNames Tmp TmpCr TmpMM

