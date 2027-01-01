function R = run_pcm_case(m, fs, mu, L, mp, scheme, T, label, outDir)
% RUN_PCM_CASE Runs the full PCM chain once and draws the 5 required figures.
%   source -> Sampler -> Quantizer -> Encoder -> Decoder -> ReconstructionFilter
% m      : function handle of the source, e.g. @(t) 5*cos(2*pi*10*t)
% fs     : sampling frequency (Hz)
% mu     : mu-law parameter (0 selects the uniform mid-rise quantizer)
% L, mp  : number of levels and peak quantization level
% scheme : 'unipolar-nrz', 'polar-nrz' or 'manchester'
% T      : signal duration (s);  label : text used in titles and file names
% R      : structure with the numerical results

    sps = 20;                                 % waveform samples per bit
    dt = min(1/5000, 1/(100*fs));             % fine grid standing for "analog" time
    tFine = 0:dt:(T-dt/2);
    mFine = m(tFine);
    if isscalar(mFine), mFine = mFine*ones(size(tFine)); end
    if mu == 0, quantType = 'uniform'; else, quantType = 'mulaw'; end

    % ---- Transmitter ----
    [ts, ms] = Sampler(m, fs, T, 0);
    [mq, indices, levels] = Quantizer(ms, quantType, L, mp, mu);
    [tx, tw, bits] = Encoder(indices, L, scheme, sps);
    % ---- Receiver (ideal channel, as in Fig. 1 of the assignment) ----
    [mqDecoded, decodedIndices] = Decoder(tx, L, scheme, numel(ts), levels, sps);
    yFine = ReconstructionFilter(mqDecoded, fs, ts, tFine);

    nbits = numel(bits)/numel(ts);
    bitRate = fs*nbits;
    tBit = tw/bitRate;
    tag = strrep(label, ' ', '');
    if ~exist(outDir,'dir'), mkdir(outDir); end
    tShow = min(T, max(8/fs, 0.5));           % part of the record shown in figures 1, 2, 4

    A = max([abs(mFine) mp]); yl = [-1.2 1.75]*A;          % head-room for the legend

    f = figure('Name',[label ' - Figure 1']);
    plot(tFine, mFine, 'b', 'LineWidth',1.3); hold on;
    stem(ts, ms, 'r', 'filled'); grid on; xlim([0 tShow]);
    xlabel('Time (s)'); ylabel('Amplitude'); legend('Source m(t)','Samples m(nT_s)','Orientation','horizontal','Location','north'); ylim(yl);
    title(sprintf('%s: source and sampled signal (f_s = %g Hz)', label, fs));
    save_png(f, fullfile(outDir,[tag '_Fig1.png']), 6.5, 2.6);

    f = figure('Name',[label ' - Figure 2']);
    stem(ts, ms, 'r', 'filled'); hold on;
    stairs(ts, mq, 'b', 'LineWidth',1.3); grid on; xlim([0 tShow]);
    xlabel('Time (s)'); ylabel('Amplitude'); legend('Sampled','Quantized','Orientation','horizontal','Location','north'); ylim(yl);
    title(sprintf('%s: sampled and quantized signal (%s, L = %d, mu = %g)', label, quantType, L, mu));
    save_png(f, fullfile(outDir,[tag '_Fig2.png']), 6.5, 2.6);

    f = figure('Name',[label ' - Figure 3']);
    nShow = min(numel(bits), 4*nbits);        % first four code words
    k = 1:(nShow*sps);
    stairs(tBit(k), tx(k), 'b', 'LineWidth',1.4); grid on; hold on;
    for b = 1:nShow
        text((b-0.5)/bitRate, 1.25, sprintf('%d',bits(b)), 'HorizontalAlignment','center');
    end
    xlim([0 nShow/bitRate]); ylim([-1.5 1.5]);
    xlabel('Time (s)'); ylabel('Line-code level');
    title(sprintf('%s: %s output, first %d bits (R_b = %g bit/s)', label, scheme, nShow, bitRate));
    save_png(f, fullfile(outDir,[tag '_Fig3.png']), 6.5, 2.6);

    f = figure('Name',[label ' - Figure 4']);
    plot(tFine, mFine, 'b', 'LineWidth',1.3); hold on;
    plot(tFine, yFine, 'r--', 'LineWidth',1.3); grid on;
    mid = max(0, T/2 - tShow/2); xlim([mid mid+tShow]);   % centre of record: no edge effect
    xlabel('Time (s)'); ylabel('Amplitude'); legend('Source','Destination output','Orientation','horizontal','Location','north'); ylim(yl);
    title(sprintf('%s: source and destination output', label));
    save_png(f, fullfile(outDir,[tag '_Fig4.png']), 6.5, 2.6);

    % Two-sided amplitude spectra on a common frequency axis
    flim = 2.5*fs; df = 1/T;
    fr = (-floor(flim/df):floor(flim/df))*df;
    A1 = line_spectrum(mFine, tFine, fr);
    A2 = line_spectrum(ms, ts, fr);           % impulse-sampled signal: repeats every fs
    in = tFine >= 0.2*T & tFine < 0.8*T;      % central part, away from filter edges
    w = 0.5*(1-cos(2*pi*(0:sum(in)-1)/sum(in)));
    A3 = line_spectrum(yFine(in).*w/mean(w), tFine(in), fr);
    f = figure('Name',[label ' - Figure 5']);
    D = {A1,A2,A3}; N = {'Source input |M(f)|','Sampled signal |M_s(f)| / f_s','Destination output |Y(f)|'};
    for q = 1:3
        subplot(3,1,q); plot(fr, D{q}, 'b', 'LineWidth',1.2); grid on; hold on;
        yl = 1.15*max([D{q} 1e-3]); plot([-fs/2 -fs/2 NaN fs/2 fs/2],[0 yl NaN 0 yl],'r--');
        xlim([-flim flim]); ylim([0 yl]); title(N{q}); ylabel('Amplitude');
        if q < 3, set(gca,'XTickLabel',[]); end
    end
    xlabel(sprintf('Frequency (Hz)      red dashed lines: +/- f_s/2,  %s', label));
    save_png(f, fullfile(outDir,[tag '_Fig5.png']), 6.5, 4.6);

    % ---- Numerical results ----
    e = ms - mq;
    R.bitsPerSample = nbits;  R.bitRate = bitRate;
    R.maxQuantError = max(abs(e));
    R.sqnr_dB = 10*log10(mean(ms.^2)/max(mean(e.^2),eps));
    R.decodeOK = isequal(indices, decodedIndices);
    R.outputPeak = max(abs(yFine(in)));
    half = fr >= 0; [~,i1] = max(A3.*half.*(fr>0.5*df)); R.outputFreq = fr(i1);
    [~,i0] = max(A1.*half); R.sourceFreq = fr(i0);
    R.outputAmp = 2*A3(i1);  R.outputDC = mean(yFine(in).*w/mean(w));
    R.recon_dB = 10*log10(mean(mFine(in).^2)/max(mean((mFine(in)-yFine(in)).^2),eps));
    fprintf('\n%s: fs = %g Hz, mu = %g, L = %d, mp = %g, %s\n', label, fs, mu, L, mp, scheme);
    fprintf('  bits/sample = %d, bit rate = %g bit/s, decoder error-free = %d\n', nbits, bitRate, R.decodeOK);
    fprintf('  max |quantization error| = %.4f, sample SQNR = %.2f dB\n', R.maxQuantError, R.sqnr_dB);
    fprintf('  strongest line: source %.1f Hz, destination %.1f Hz (amplitude %.3f), destination DC = %.3f\n', ...
        R.sourceFreq, R.outputFreq, R.outputAmp, R.outputDC);
    fprintf('  signal-to-error ratio, source vs destination = %.2f dB\n', R.recon_dB);
end
