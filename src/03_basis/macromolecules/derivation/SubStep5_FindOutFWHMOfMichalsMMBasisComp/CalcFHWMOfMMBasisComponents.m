
clearvars
addpath('../dep')
load('../DataAndResults/MMResults_v5_2.mat')
clear FWHMOfMMBasisSetComp

%%

PPMsOfMMs = [3.05 0.9 1.21 1.43 1.67 2.04 2.26 2.99 3.21 3.77];

ppm = compute_chemshift_vector(Par.LarmorFreq,Par.SpecDt,Par.vecSize);
MMNames = fieldnames(MMFIDsOfBasisSetComp); 
for ii=1:numel(MMNames); 
    CurField = MMNames{ii}; MMFIDsOfBasisSetComp.(CurField) = (MMFIDsOfBasisSetComp.(CurField)); 
    FWHMOfMMBasisSetComp.(CurField) = 123.240*fwhm_v2(ppm,real(fftshift(fft((MMFIDsOfBasisSetComp.(CurField))))),[PPMsOfMMs(ii)-0.3 PPMsOfMMs(ii)+0.3]);
end


%%
save('../DataAndResults/MMResults_v5_2.mat','FWHMOfMMBasisSetComp','-append');


