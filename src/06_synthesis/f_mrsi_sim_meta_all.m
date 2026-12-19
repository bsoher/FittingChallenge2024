function f_mrsi_sim_meta_all(SubjectID,dataPath,commonPath)
% Metabolite and macromolecular signals of one subject on the 64 x 64 x 32
% grid, and the ground-truth metabolite maps.
%
% Reads   <ID>/<ID>_lipid.mat               (B0 map and tissue maps)
%         <commonPath>/meta_mm_basis.mat    (basis functions, stage 3)
%         <commonPath>/slr40_8k.mat         (slab excitation profile, stage 2)
% Writes  <ID>/<ID>_meta_mm.mat
    % Load data
    % load anatomical structural images
    load([dataPath,SubjectID,'/',SubjectID,'_lipid.mat'],'B0map','Iref','tissue_map','t','dt');

    % load basis functions
    load([commonPath,'meta_mm_basis.mat'],'VtMetaHr','VtMMHr','dtHr','VtMeta','VtMM','hzpppm','ppmoff');

    % set spectrum parameters
    % concentration: metabolites
    %      {'Asp';'GABA';'Gln';'Glu';'Lac';'Lac41';'NAA';'NAAG';'PE';'PE40';'Tau';'mIns';'sIno';'tCho';'tCr';'tCr39';}
    %      {    1;    2;    3;    4;    5;    6;      7;    8;    9;   10;   11;   12;   13;   14;   15;   16;}  
    c_gm  = [3.70, 1.86, 3.90, 8.60,    0,    0,  10.98, 1.40, 2.12, 2.12, 1.93, 4.30, 0.50, 1.38, 6.90, 6.90]*1e-3; % M
    c_wm  = [2.07, 0.88, 2.20, 6.00,    0,    0,   7.49, 2.60, 2.12, 2.12, 1.74, 3.10, 0.57, 1.78, 5.50, 5.50]*1e-3; % M
    T2_gm = [ 200,  200,  200,  200,  200,  200,    261,  261,  200,  200,  200,  200,  200,  235,  160,  160]*1e-3; % s
    T2_wm = [ 200,  200,  200,  200,  200,  200,    351,  351,  200,  200,  200,  200,  200,  239,  177,  177]*1e-3; % s
    T1_gm = 1300*1e-3; % s
    T1_wm = 1300*1e-3; % s
    T1_mm = 250*1e-3; % s
    Nm    = length(c_gm);

    % concentration: macromolecular signals
    cmm_gm = 0.4*[0.14049*0.8, 0.24152/1.5, 0.27404/1.5, 0.2447/1.5, 0.099662*3, 0.045433*3, 0.35101, 0.20234, 0.33077].*c_gm(Nm);
    cmm_wm = 0.4*[0.14225*0.8, 0.24152/1.5, 0.27404/1.5, 0.2447/1.5, 0.042158*3, 0.020042*3, 0.39498, 0.22049, 0.33268].*c_wm(Nm);
    Nmm    = length(cmm_gm);

    % load RF pulse excitation profile
    load([commonPath,'slr40_8k.mat'],'aZ','bZ','A_Gz','gammabar','z','Wz','dz');
    dim       = [64,64,32];
    B0mapLr   = imresize3d(B0map,dim);

    tissue_mapLr = zeros([dim,size(tissue_map,4)]);
    for ind = 1:size(tissue_map,4)
        temp = imresize3d(tissue_map(:,:,:,ind),dim);
        temp(temp<0) = 0;
        tissue_mapLr(:,:,:,ind) = temp;
    end

    zz        = linspace(-6.4,6.4,dim(3));
    aZzz      = interp1(z,aZ,zz,'linear');
    bZzz      = interp1(z,bZ,zz,'linear');
    cos_theta = 1-2.*abs(bZzz).^2;
    sin_theta = 2.*conj(aZzz).*bZzz;

    % build a basic phantom
    IrefLr = imresize3d(Iref,dim);
    IrefLr = abs(IrefLr)./max(abs(IrefLr(:)));

    Nt       = length(t);
    dim_xt   = [dim,Nt];
    xtMeta   = zeros(dim_xt);
    xtMM     = zeros(dim_xt);
    metaMap  = zeros([dim,Nm]);
    TR       = 450*1e-3;

    [gy, gx, gz] = gradient(B0mapLr);
    g            = sqrt(gx.^2 + gy.^2 + gz.^2);
    a            = 130*1e-4;
    a_std        = 5*1e-4;

    for indz = 1:dim_xt(3)
    for indy = 1:dim_xt(2)
        for indx = 1:dim_xt(1)
            T2p = (150-g(indy,indx,indz)*12.5)*1e-3;
            if(T2p<20*1e-3)
                T2p = 20*1e-3;
            end
            tta      = a + a_std*randn(1,1);

            for indm = 1:Nm
                a_gm    = (1-exp(-TR/T1_gm))/(1-cos_theta(indz)*exp(-TR/T1_gm))*real(sin_theta(indz))...
                        .*(tissue_mapLr(indy,indx,indz,1).*c_gm(indm));
                temp_gm = a_gm.*VtMeta(indm,:).*exp(-t*(1./T2_gm(indm)));
                a_wm    = (1-exp(-TR/T1_wm))/(1-cos_theta(indz)*exp(-TR/T1_wm))*real(sin_theta(indz))...
                        .*(tissue_mapLr(indy,indx,indz,2).*c_wm(indm));
                temp_wm = a_wm.*VtMeta(indm,:).*exp(-t*(1./T2_wm(indm)));

                % with B0 inhomogeneity
                temp    = (temp_gm+temp_wm).*exp(1i*2*pi*B0mapLr(indy,indx,indz).*t-t./T2p);
                temp    = temp.*exp(-t.^2./tta);
                xtMeta(indy,indx,indz,:)     = reshape(temp,[1,1,1,Nt]) + xtMeta(indy,indx,indz,:);
                metaMap(indy,indx,indz,indm) = a_gm + a_wm;
            end

            for indm = 1:Nmm
                temp_gm = (1-exp(-TR/T1_mm))/(1-cos_theta(indz)*exp(-TR/T1_mm))*real(sin_theta(indz))...
                        .*(tissue_mapLr(indy,indx,indz,1).*cmm_gm(indm));
                temp_gm = temp_gm.*VtMM(indm,:);
                temp_wm = (1-exp(-TR/T1_mm))/(1-cos_theta(indz)*exp(-TR/T1_mm))*real(sin_theta(indz))...
                        .*(tissue_mapLr(indy,indx,indz,2).*cmm_wm(indm));
                temp_wm = temp_wm.*VtMM(indm,:);
            
                % with B0 inhomogeneity
                temp    = (temp_gm+temp_wm).*exp(1i*2*pi*B0mapLr(indy,indx,indz).*t-t./T2p);
                temp    = temp.*exp(-t.^2./tta).*exp(-t./(30*1e-3));
                xtMM(indy,indx,indz,:) = reshape(temp,[1,1,1,Nt]) + xtMM(indy,indx,indz,:);
            end

        end
    end
    end

    % save data
    save([dataPath,SubjectID,'/',SubjectID,'_meta_mm.mat'],'-v7.3','IrefLr','tissue_mapLr','xtMeta','xtMM','metaMap','B0mapLr');

end
