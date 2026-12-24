load('../DataAndResults/MMResults_v4.mat')
PathToSave = '../DataAndResults/BasisSetFor3T/jmrui/Output'; 


dTOrig = 8.0389e-05; dTWanted = 3.333333e-5; 
TOrig = 0:dTOrig:(dTOrig*32767); TWanted = 0:dTWanted:(dTWanted*32767); 


MMNames = fieldnames(MMData); 

TemplateFile = [PathToSave '/NAA.txt'];
TemplateData = importdata(TemplateFile);

TextHeader = [];
for ii = 1:numel(TemplateData.textdata)
    TextHeader = [TextHeader TemplateData.textdata{ii} newline];
    
    if(ii == 1 || ii == 2)
       TextHeader = [TextHeader newline];
    end
    if(ii == 14)
       TextHeader = [TextHeader newline newline];
    end
    
end


for ii = 1:numel(MMNames)
    CurMM = MMNames{ii}; 
    MMDataInterp.(CurMM) = dTOrig/dTWanted*interp1(TOrig,MMData.(CurMM),TWanted); 
    Tmp = cat(1,real(MMDataInterp.(CurMM)),imag(MMDataInterp.(CurMM)),real(fftshift(fft(real(MMDataInterp.(CurMM)) +1i*imag(MMDataInterp.(CurMM))))),imag(fftshift(fft(real(MMDataInterp.(CurMM)) +1i*imag(MMDataInterp.(CurMM))))));
    
    Curfid = fopen([PathToSave,'/' CurMM '.txt'],'w+'); 
    
    fprintf(Curfid,'%s',TextHeader); 
    
    fprintf(Curfid,'%6.4E\t%6.4E\t%6.4E\t%6.4E\n',Tmp); 
    fclose(Curfid); 
end

