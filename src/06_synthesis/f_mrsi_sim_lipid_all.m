function f_mrsi_sim_lipid_all(SubjectID,rot_angle,z_start,z_end,dataPath,df)
% Lipid signal of one subject on the 128 x 128 x 64 grid, and the anatomical
% reference, tissue maps, brain mask and B0 map on the same grid.
%
%   SubjectID   HCP ID of the subject, e.g. '146432_3T'
%   rot_angle   angle (degrees) of the rotation that tilts the head into the
%               imaging slab (imrotate3 about the axis [0,1,0])
%   z_start,    slice indices on the grid of the T1-weighted image; the slab
%   z_end       consists of the 182 slices centred on their midpoint
%   dataPath    folder that holds the subject folders
%   df          global frequency offset added to the B0 map (Hz, default 0)
%
% Reads   <ID>/<ID>_segmentation_output.mat          (stage 1)
%         <ID>/lipid_registered/Lipid2T1w_echo_*.nii.gz   (stage 5)
% Writes  <ID>/<ID>_lipid.mat
    z0        = round((z_start+z_end)/2);
    z_range   = z0-91:z0+90;

    if nargin < 6
        df = 0;
    end

    % load data
    % load anatomical structural images
    load([dataPath,SubjectID,'/',SubjectID,'_segmentation_output.mat'],'segOut','b0ph_data_interp','mprage_data');

    % load first echo 
    dataLipidPath = [dataPath,SubjectID,'/','lipid_registered'];
    xtIm = niftiread([dataLipidPath,'/Lipid2T1w_echo_1_r.nii.gz']) ...
        + 1i*niftiread([dataLipidPath,'/Lipid2T1w_echo_1_i.nii.gz']);
    dim = size(xtIm);

    % rotation
    mprage_rotate = imrotate3(mprage_data,rot_angle,[0,1,0],'nearest','crop');
    xtIm_rotate   = imrotate3(abs(xtIm),rot_angle,[0,1,0],'nearest','crop');
    b0ph_rotate   = imrotate3(b0ph_data_interp,rot_angle,[0,1,0],'nearest','crop');
    ttissue_map   = flip(flip(permute(segOut,[3,2,1,4]),2),3);
    ttissue_map   = ttissue_map./max(ttissue_map(:));
    ttissue_map2  = zeros(size(ttissue_map));
    for ind = 1:6
        ttissue_map2(:,:,:,ind) = imrotate3(ttissue_map(:,:,:,ind),rot_angle,[0,1,0],'nearest','crop');
    end

    temp      = sum(ttissue_map2(:,:,:,1:3),4);
    brainMask = temp>0.8;
    xtIm_rotate(brainMask) = 0;

    % determine affine transformation
    [optimizer,metric] = imregconfig('multimodal');
    tform_array = {};
    tic;
    for ind = 1:length(z_range)
        ImMoving = squeeze(abs(xtIm_rotate(:,:,z_range(ind))));
        ImFixed  = squeeze(ttissue_map2(:,:,z_range(ind),5));
        
        if(sum(ImMoving(:))>0)
            try
                tform = imregtform(ImMoving,ImFixed,'affine',optimizer,metric);
                tform_array{ind} = tform;
            catch
                tform_array{ind} = [];
            end
        else
            tform_array{ind} = [];
        end
    end
    toc,

    % build lipid signal
    dim_xt  = [128,128,64,386];
    xtLipid = zeros(dim_xt);
    tdim    = dim(1:2);
    tdim2   = dim_xt(1:3);

    poolObj = parpool;
    parfor indt = 1:dim_xt(4)
        % load data
        xtIm = niftiread([dataLipidPath,'/Lipid2T1w_echo_',num2str(indt),'_r.nii.gz']) ...
        + 1i*niftiread([dataLipidPath,'/Lipid2T1w_echo_',num2str(indt),'_i.nii.gz']);
        
        % rotation
        xtIm_rotate = imrotate3(real(xtIm),rot_angle,[0,1,0],'nearest','crop') ...
                    + 1i*imrotate3(imag(xtIm),rot_angle,[0,1,0],'nearest','crop');
        
        % apply mask
        xtIm_rotate(brainMask) = 0;

        % registration
        xtIm_rotate2 = zeros([tdim,length(z_range)]);
        for ind = 1:length(z_range)
            if ~isempty(tform_array{ind})
                ImMoving  = squeeze(real(xtIm_rotate(:,:,z_range(ind))));
                ImWarpedR = imwarp(ImMoving,tform_array{ind},'OutputView',imref2d(tdim));
                ImMoving  = squeeze(imag(xtIm_rotate(:,:,z_range(ind))));
                ImWarpedI = imwarp(ImMoving,tform_array{ind},'OutputView',imref2d(tdim));
                xtIm_rotate2(:,:,ind) = ImWarpedR + 1i*ImWarpedI;
            end
        end

        % resize
        xtLipid(:,:,:,indt) = imresize3d(xtIm_rotate2,tdim2);
    end
    delete(poolObj);

    % extra house cleaning work
    % anantomical reference image
    dim_high   = [128,128,64];
    Iref       = imresize3d(mprage_rotate(:,:,z_range),dim_high);
    Iref       = abs(Iref)./max(abs(Iref(:)));
    tissue_map = zeros([dim_high,6]);
    for indt = 1:6
        temp = imresize3d(ttissue_map2(:,:,z_range,indt),dim_high);
        temp(temp<0) = 0;
        tissue_map(:,:,:,indt) = temp;
    end

    % brain mask
    brainMask = sum(tissue_map(:,:,:,1:3),4)>0.92;
    for indz = 1:dim_high(3)
        brainMask(:,:,indz) = imfill(brainMask(:,:,indz),'holes');
    end

    % B0 map
    ttB0map = b0ph_rotate(:,:,z_range)/4096/2/2.46*1e3;
    tB0map  = imresize3d(ttB0map,dim_high);
    temp    = tB0map(brainMask(:,:,13:52));
    B0map   = tB0map - mean(temp(:)) + df;
    B0map(tissue_map(:,:,:,6)>0.9) = 0;

    % add B0 inhomogeneity
    dt = 830*1e-6;
    Nt = 386;
    t  = reshape((0:Nt-1)*dt,1,Nt);
    B0Inhomo = exp(1i*2*pi*B0map(:)*t);
    xtLipid  = reshape(xtLipid,[],Nt);
    xtLipid  = reshape(xtLipid.*B0Inhomo,dim_xt);

    % save data
    save([dataPath,SubjectID,'/',SubjectID,'_lipid.mat'],'-v7.3','xtLipid','B0map','Iref','tissue_map','brainMask','t','dt');

end
