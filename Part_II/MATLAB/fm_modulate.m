function [s, instFreq, deltaF] = fm_modulate(m, Fs, fc, beta, W, Ac)
% FM_MODULATE Frequency-modulates a normalized message signal.
% Peak frequency deviation: deltaF = beta*W; message is expected approximately in [-1,1].
    if nargin<6 || isempty(Ac), Ac=1; end
    validateattributes(Fs,{'numeric'},{'scalar','positive'});
    validateattributes(fc,{'numeric'},{'scalar','positive','<',Fs/2});
    validateattributes(beta,{'numeric'},{'scalar','positive'});
    validateattributes(W,{'numeric'},{'scalar','positive'});
    m=m(:).';
    deltaF=beta*W;
    integralM=cumsum(m)/Fs;
    phase=2*pi*fc*(0:numel(m)-1)/Fs + 2*pi*deltaF*integralM;
    s=Ac*cos(phase);
    instFreq=fc+deltaF*m;
end
