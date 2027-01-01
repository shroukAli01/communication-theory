function y = fft_filter(x, Fs, cutoff)
% FFT_FILTER Zero-phase ideal low-pass filter using the FFT.
% x: signal, Fs: sampling frequency, cutoff: one-sided cutoff in Hz.
    validateattributes(Fs,{'numeric'},{'scalar','positive','finite'});
    validateattributes(cutoff,{'numeric'},{'scalar','positive','<',Fs/2});
    wasRow = isrow(x);
    x = x(:);
    N = numel(x);
    X = fft(x);
    f = (0:N-1)'*(Fs/N);
    f(f>Fs/2) = f(f>Fs/2)-Fs;
    X(abs(f)>cutoff)=0;
    y = real(ifft(X));
    if wasRow, y=y.'; end
end
