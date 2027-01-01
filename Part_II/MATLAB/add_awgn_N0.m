function [y, N0] = add_awgn_N0(x, Fs, W, snrBBdB)
% ADD_AWGN_N0 Adds white Gaussian noise of two-sided density N0/2.
% The level is set by the baseband reference SNR used in the lectures:
%     SNR_BB = Pt/(N0*W),   Pt = mean(x.^2)
% Sampled at Fs, the noise fills 0..Fs/2, so its variance is N0*Fs/2.
    Pt = mean(x.^2);
    if Pt <= 0, error('Input signal must have nonzero power.'); end
    N0 = Pt/(W*10^(snrBBdB/10));
    y = x + sqrt(N0*Fs/2)*randn(size(x));
end
