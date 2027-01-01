function y = fft_bandpass(x, Fs, f1, f2)
% FFT_BANDPASS Zero-phase ideal band-pass filter (pre-detection filter).
    wasRow = isrow(x); x = x(:); N = numel(x);
    f = (0:N-1)'*(Fs/N); f(f>Fs/2) = f(f>Fs/2) - Fs;
    X = fft(x); X(abs(f)<f1 | abs(f)>f2) = 0;
    y = real(ifft(X));
    if wasRow, y = y.'; end
end
