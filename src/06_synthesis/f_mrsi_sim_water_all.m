function f_mrsi_sim_water_all(SubjectID,dataPath,commonPath)
% Residual water signal of one subject after WET water suppression, on the
% 128 x 128 x 64 grid.
%
% Reads   <ID>/<ID>_lipid.mat                 (B0 map and tissue maps)
%         <commonPath>/wet1_suppression.mat   (look-up table, stage 2)
% Writes  <ID>/<ID>_water.mat
%
% The unsuppressed water signal xtWater is computed alongside but not stored.
    % load data
    % load anatomical structural images
    load([dataPath,SubjectID,'/',SubjectID,'_lipid.mat'],'B0map','Iref','tissue_map','t','dt');

    % load WET pulse simulation
    load([commonPath,'wet1_suppression.mat'],'MzWet','T1','B0','aZzz', 'bZzz');

    % generate simulated water signal
    % concentration
    c_gm   = 80/100*55.2; 
    c_wm   = 70/100*55.2;
    c_soft = 85/100*55.2;
    c_csf  = 100/100*55.2; % percentage of proton centration in water, pu
    % molarity of pure water: 55.2M

    % T1: GM, 1330+/-20; WM, 830+/-20; CSF, 4500+/-400; Soft, 1200+/-100.
    indT1GM   = find(round(T1*1000)==1330); 
    dT1GM     = 2;
    indT1WM   = find(round(T1*1000)==830);
    dT1WM     = 2;
    indT1CSF  = find(round(T1*1000)==4500);
    dT1CSF    = 40;
    indT1Soft = find(round(T1*1000)==1200);
    dT1Soft   = 10;
    T2_gm     = 110*1e-3;
    T2_wm     = 80*1e-3;
    T2_csf    = 1800*1e-3;
    T2_soft   = 60*1e-3;
    T2_std    = 5*1e-3;

    TR         = 450*1e-3;
    Nt         = 386;
    dim_xt     = [128,128,64,Nt];
    xtWaterWet = zeros(dim_xt);
    xtWater    = zeros(dim_xt);
    dt         = 830*1e-6;
    t          = (0:Nt-1)*dt;
    sin_theta  = 2.*conj(aZzz).*bZzz;
    cos_theta  = 1-2.*abs(bZzz).^2;

    [gy, gx, gz] = gradient(B0map);
    g = sqrt(gx.^2 + gy.^2 + gz.^2);

    %
    for indz = 1:dim_xt(3)
    for indy = 1:dim_xt(2)
        for indx = 1:dim_xt(1)
            for indm = 1:length(c_gm)
                indB0   = round(B0map(indy,indx,indz)) + round(length(B0)/2);
                if(indB0>length(B0))
                    indB0 = length(B0);
                elseif(indB0<1)
                    indB0 = 1;
                end
        
                % gray matter
                tempT2      = T2_gm+T2_std*randn(1,1);
                tt_ind      = indT1GM+randi([-dT1GM,dT1GM]);
                a_gm        = (1-exp(-TR/T1(tt_ind)))/(1-cos_theta(indz)*exp(-TR/T1(tt_ind)))*sin_theta(indz)...
                                .*(tissue_map(indy,indx,indz,1).*c_gm(indm));
                temp_gm     = a_gm.*exp(-t*(1./tempT2));
                temp_gm_wet = MzWet(indz,indB0,tt_ind)*sin_theta(indz).*(tissue_map(indy,indx,indz,1).*c_gm(indm))...
                                .*exp(-t*(1./tempT2));
        
                % white matter
                tempT2      = T2_wm+T2_std*randn(1,1);
                tt_ind      = indT1WM+randi([-dT1WM,dT1WM]);
                a_wm        = (1-exp(-TR/T1(tt_ind)))/(1-cos_theta(indz)*exp(-TR/T1(tt_ind)))*sin_theta(indz)...
                                .*(tissue_map(indy,indx,indz,2).*c_wm(indm));
                temp_wm     = a_wm.*exp(-t*(1./tempT2));
                temp_wm_wet = MzWet(indz,indB0,tt_ind)*sin_theta(indz).*(tissue_map(indy,indx,indz,2).*c_wm(indm))...
                                .*exp(-t*(1./tempT2));
        
                % csf
                tempT2        = T2_csf+T2_std*randn(1,1);
                tt_ind       = indT1CSF+randi([-dT1CSF,dT1CSF]);
                a_csf        = (1-exp(-TR/T1(tt_ind)))/(1-cos_theta(indz)*exp(-TR/T1(tt_ind)))*sin_theta(indz)...
                                .*(tissue_map(indy,indx,indz,3).*c_csf(indm));
                temp_csf     = a_csf.*exp(-t*(1./tempT2));
                temp_csf_wet = MzWet(indz,indB0,tt_ind)*sin_theta(indz).*(tissue_map(indy,indx,indz,3).*c_csf(indm))...
                                .*exp(-t*(1./tempT2));
        
                % soft
                tempT2        = T2_soft+T2_std*randn(1,1);
                tt_ind        = indT1Soft+randi([-dT1Soft,dT1Soft]);
                a_soft        = (1-exp(-TR/T1(tt_ind)))/(1-cos_theta(indz)*exp(-TR/T1(tt_ind)))*sin_theta(indz)...
                                .*(tissue_map(indy,indx,indz,5).*c_soft(indm));
                temp_soft     = a_soft.*exp(-t*(1./tempT2));
                temp_soft_wet = MzWet(indz,indB0,tt_ind)*sin_theta(indz).*(tissue_map(indy,indx,indz,5).*c_soft(indm))...
                                .*exp(-t*(1./tempT2));
        
                %
                T2p = (150-g(indy,indx,indz)*12.5)*1e-3;
                if(T2p<20*1e-3)
                    T2p = 20*1e-3;
                end
                temp = (temp_gm+temp_wm+temp_csf+temp_soft).*exp(1i*2*pi*B0map(indy,indx,indz).*t-t./T2p);
                xtWater(indy,indx,indz,:) = reshape(temp,[1,1,1,Nt]) + xtWater(indy,indx,indz,:);
        
                temp = (temp_gm_wet+temp_wm_wet+temp_csf_wet+temp_soft_wet).*exp(1i*2*pi*B0map(indy,indx,indz).*t-t./T2p);
                xtWaterWet(indy,indx,indz,:) = reshape(temp,[1,1,1,Nt]) + xtWaterWet(indy,indx,indz,:);
            end
        end
    end
    end

    % save data
    save([dataPath,SubjectID,'/',SubjectID,'_water.mat'],'-v7.3','xtWaterWet');

end

