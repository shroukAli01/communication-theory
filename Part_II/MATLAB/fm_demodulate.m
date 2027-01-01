function mhat = fm_demodulate(s, Fs, fc, deltaF, W)
% FM_DEMODULATE FM discriminator using an FFT analytic signal.
% Only the angle of z(t) is used, so amplitude variations are discarded:
% this is the ideal limiter that precedes the discriminator in Lecture 7.
% No Signal Processing Toolbox is required.
    s=s(:).';
    N=numel(s);
    S=fft(s);
    H=zeros(1,N);
    if mod(N,2)==0
        H(1)=1; H(N/2+1)=1; H(2:N/2)=2;
    else
        H(1)=1; H(2:(N+1)/2)=2;
    end
    z=ifft(S.*H);
    phase=unwrap(angle(z));
    % fm_modulate forms phase(n) = phase(n-1) + ... m(n), so the difference
    % phase(n)-phase(n-1) belongs to sample n (no one-sample offset).
    instFreq=[NaN, diff(phase)*Fs/(2*pi)];
    mhat=(instFreq-fc)/deltaF;
    mhat(1)=mhat(2);
    mhat=fft_filter(mhat,Fs,min(W,0.45*Fs));
    % Remove small discriminator DC offset.
    mhat=mhat-mean(mhat);
end
