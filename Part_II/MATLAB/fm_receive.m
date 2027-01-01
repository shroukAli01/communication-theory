function mhat = fm_receive(r, Fs, fc, deltaF, W)
% FM_RECEIVE Complete FM receiver:
%   band-pass filter of Carson bandwidth -> limiter + discriminator -> LPF (W)
    B = 2*(deltaF + W);
    r = fft_bandpass(r, Fs, max(fc-B/2, 0), min(fc+B/2, Fs/2));
    mhat = fm_demodulate(r, Fs, fc, deltaF, W);
end
