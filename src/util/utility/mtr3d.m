function ktr = mtr3d(k,NewSize,shift_on)
% perform 3d truncation
% Bryan Clifford
%

if nargin<3
	shift_on = 1; % truncation for shift_on data
end
temp         = size(k);
NyHr         = temp(1);
NxHr         = temp(2);
NzHr         = temp(3);
NyLr         = NewSize(1);
NxLr         = NewSize(2);
NzLr         = NewSize(3);

if shift_on
    ktr      = k((NyHr/2+1-NyLr/2):(NyHr/2+NyLr/2),...
                 (NxHr/2+1-NxLr/2):(NxHr/2+NxLr/2),...
                 (NzHr/2+1-NzLr/2):(NzHr/2+NzLr/2),:,:);
else
	Nt       = temp(4);
    if (length(temp)>4)
        Nc   = temp(5);
    else
        Nc   = 1;
    end
	ktr      = zeros(NyLr,NxLr,NzLr,Nt,Nc);
	% (0,0,0) Quadrant
	ktr(1:NyLr/2,1:NxLr/2,1:NzLr/2,:,:) ...
             = k(1:NyLr/2,1:NxLr/2,1:NzLr/2,:,:);
	% (0,1,0) Quadrant
	ktr(1:NyLr/2,NxLr/2+1:NxLr,1:NzLr/2,:,:) ...
             = k(1:NyLr/2,(NxHr-NxLr/2+1):NxHr,1:NzLr/2,:,:);
	% (1,0,0) Quadrant
	ktr(NyLr/2+1:NyLr,1:NxLr/2,1:NzLr/2,:,:) ...
             = k((NyHr-NyLr/2+1):NyHr,1:NxLr/2,1:NzLr/2,:,:);
	% (1,1,0) Quadrant
	ktr(NyLr/2+1:NyLr,NxLr/2+1:NxLr,1:NzLr/2,:,:) ...
             = k((NyHr-NyLr/2+1):NyHr,(NxHr-NxLr/2+1):NxHr,1:NzLr/2,:,:);
    % (0,0,1) Quadrant
    ktr(1:NyLr/2,1:NxLr/2,NzLr/2+1:NzLr,:,:) ...
             = k(1:NyLr/2,1:NxLr/2,(NzHr-NzLr/2+1):NzHr,:,:);
    % (0,1,1) Quadrant
    ktr(1:NyLr/2,NxLr/2+1:NxLr,NzLr/2+1:NzLr,:,:) ...
             = k(1:NyLr/2,(NxHr-NxLr/2+1):NxHr,(NzHr-NzLr/2+1):NzHr,:,:);
    % (1,0,1) Quadrant
    ktr(NyLr/2+1:NyLr,1:NxLr/2,NzLr/2+1:NzLr,:,:) ...
             = k((NyHr-NyLr/2+1):NyHr,1:NxLr/2,(NzHr-NzLr/2+1):NzHr,:,:);
    % (1,1,1) Quadrant
    ktr(NyLr/2+1:NyLr,NxLr/2+1:NxLr,NzLr/2+1:NzLr,:,:) ...
             = k((NyHr-NyLr/2+1):NyHr,(NxHr-NxLr/2+1):NxHr,(NzHr-NzLr/2+1):NzHr,:,:);
end