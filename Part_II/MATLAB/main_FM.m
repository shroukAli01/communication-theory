%% CIE 337 - Final Project, Part II: FM system with and without noise
% Base MATLAB only (no toolbox needed). Figures are saved in FM_Results.
clear; close all; clc;
rand('state',7); randn('state',7);            %#ok<RAND> repeatable noise

%% 1) Parameters (edit here)
Tdur = 0.5;            % duration (s)
W    = 4e3;            % message bandwidth = output low-pass cut-off (Hz)
fc   = 60e3;           % carrier (Hz); scaled down from the 92 MHz hardware
Fs   = 480e3;          % simulation sampling rate (Hz)
Ac   = 1;              % carrier amplitude
betaList = [0.5 1 2 5];% deviation ratios, beta = deltaF/W
betaDemo = 2;
snrBB    = 0:3:45;     % baseband reference SNR, Pt/(N0*W), in dB
nTrials  = 2;
trim     = 0.05;       % part of the record dropped at each end
out = 'FM_Results'; if ~exist(out,'dir'), mkdir(out); end

%% 2) Message: three tones inside W, peak normalised to 1
t = 0:1/Fs:Tdur-1/Fs;
m = 0.65*cos(2*pi*700*t) + 0.25*cos(2*pi*1500*t) + 0.10*cos(2*pi*3000*t);
m = m/max(abs(m));  Pm = mean(m.^2);
fprintf('Message power Pm = %.4f (peak normalised to 1)\n', Pm);

%% 3) Noise-free system
[s, fi, deltaF] = fm_modulate(m, Fs, fc, betaDemo, W, Ac);
mh = fm_receive(s, Fs, fc, deltaF, W);
fprintf('Noise-free output SNR (beta = %g): %.1f dB\n', betaDemo, snr_out(m, mh, trim));
fprintf('  same, without the Carson band-pass filter: %.1f dB\n', snr_out(m, fm_demodulate(s,Fs,fc,deltaF,W), trim));
fprintf('Transmitted power: %.4f (theory Ac^2/2 = %.4f)\n', mean(s.^2), Ac^2/2);
n = t < 4e-3; tm = t(n)*1e3;
f = figure('Name','FM 1 - time domain');
subplot(4,1,1); plot(tm,m(n)); grid on; set(gca,'XTickLabel',[]); title('Message m(t)');
subplot(4,1,2); plot(tm,s(n)); grid on; set(gca,'XTickLabel',[]); title('FM signal s(t), constant envelope');
subplot(4,1,3); plot(tm,fi(n)/1e3); grid on; set(gca,'XTickLabel',[]); ylabel('kHz'); title('Instantaneous frequency f_i(t)');
subplot(4,1,4); plot(tm,m(n),'b',tm,mh(n),'r--'); grid on; legend('sent','recovered','Orientation','horizontal','Location','northeast'); ylim([-1.2 2.2]);
title('Demodulated message (no noise)'); xlabel('Time (ms)');
save_png(f, fullfile(out,'FM_Fig1_TimeDomain.png'), 6.5, 5.4);

%% 4) Single-tone spectrum against Bessel theory
fm = 2e3; bt = [0.2 1 2.405 5];
f = figure('Name','FM 2 - single-tone spectra');
for k = 1:4
    x = Ac*cos(2*pi*fc*t + bt(k)*sin(2*pi*fm*t));
    X = 2*abs(fft(x))/numel(x); fx = (0:numel(x)-1)*Fs/numel(x);
    q = abs(fx-fc) <= 9.5*fm; nn = -9:9;
    J = abs(besselj(nn, bt(k)));
    subplot(2,2,k); plot(fx(q)/1e3, X(q), 'b', 'LineWidth',1.1); hold on;
    plot((fc+nn*fm)/1e3, J, 'ro', 'MarkerSize',5); grid on;
    xlim([fc-9.5*fm fc+9.5*fm]/1e3); ylim([0 1.05]);
    title(sprintf('\\beta = %g', bt(k))); if k>2, xlabel('Frequency (kHz)'); end
    if k==1, legend('FFT','|J_n(\beta)|'); end
    k0 = round(fc/(Fs/numel(x))) + 1;
    fprintf('Tone beta = %5.3f: carrier FFT %.4f, |J0| %.4f, power inside Carson band %.2f %%\n', ...
        bt(k), X(k0), abs(besselj(0,bt(k))), 100*sum(X(abs(fx-fc)<=(bt(k)+1)*fm+1).^2)/sum(X(fx<Fs/2).^2));
end
save_png(f, fullfile(out,'FM_Fig2_Bessel.png'), 6.5, 4.4);

%% 5) Bandwidth of the multi-tone FM signal against Carson's rule
bs = [0.2 0.5 1 2 3 4 5]; BW = zeros(size(bs)); wm = 3e3;  % highest tone in m(t)
for k = 1:numel(bs)
    BW(k) = occupied_bw(fm_modulate(m,Fs,fc,bs(k),W,Ac), Fs, fc, 0.98);
end
carson = 2*(bs+1)*W; carsonTone = 2*(bs*W + wm);
f = figure('Name','FM 3 - bandwidth');
plot(bs,BW/1e3,'bo-',bs,carson/1e3,'rs--',bs,carsonTone/1e3,'k:','LineWidth',1.3); grid on;
xlabel('Deviation ratio \beta'); ylabel('Bandwidth (kHz)');
legend('98% power bandwidth (simulated)','Carson, W = 4 kHz','Carson, highest tone 3 kHz','Location','northwest');
save_png(f, fullfile(out,'FM_Fig3_Bandwidth.png'), 6.5, 3);
fprintf('beta: %s\nBW98 (kHz): %s\nCarson (kHz): %s\n', num2str(bs), num2str(BW/1e3,'%8.2f'), num2str(carson/1e3,'%8.2f'));

%% 6) Output SNR against channel SNR, theory and simulation
SO = zeros(numel(betaList), numel(snrBB)); TH = SO;
for b = 1:numel(betaList)
    [sb, ~, dF] = fm_modulate(m, Fs, fc, betaList(b), W, Ac);
    for q = 1:numel(snrBB)
        v = zeros(1,nTrials);
        for r = 1:nTrials
            v(r) = snr_out(m, fm_receive(add_awgn_N0(sb,Fs,W,snrBB(q)), Fs, fc, dF, W), trim);
        end
        SO(b,q) = mean(v);
    end
    TH(b,:) = snrBB + 10*log10(3*betaList(b)^2*Pm);          % Lecture 10, above threshold
    th = 10 + 10*log10(2*(betaList(b)+1));                   % predetection SNR = 10 dB
    hi = snrBB >= th+3 & snrBB <= 36;
    fprintf('beta = %.1f: gain theory %.2f dB, simulated %.2f dB, threshold SNR_BB = %.1f dB\n', ...
        betaList(b), 10*log10(3*betaList(b)^2*Pm), mean(SO(b,hi)-snrBB(hi)), th);
end
f = figure('Name','FM 4 - output SNR'); col = {'b','r','m','k'}; h = zeros(1,5);
for b = 1:numel(betaList)
    plot(snrBB, TH(b,:), [col{b} '--']); hold on;
    h(b) = plot(snrBB, SO(b,:), [col{b} 'o-'], 'LineWidth',1.3, 'MarkerSize',4);
    th = 10 + 10*log10(2*(betaList(b)+1));
    plot(th, th + 10*log10(3*betaList(b)^2*Pm), [col{b} 'd'], 'MarkerSize',9);
end
h(5) = plot(snrBB, snrBB, 'g-', 'LineWidth',1.3); grid on; ylim([-15 65]);
legend(h,'\beta = 0.5','\beta = 1','\beta = 2','\beta = 5','Baseband','Location','northwest');
xlabel('SNR_{BB} = P_t/(N_0W) (dB)'); ylabel('Output SNR (dB)');
title('Solid: simulation   dashed: theory   diamond: 10 dB predetection SNR');
save_png(f, fullfile(out,'FM_Fig4_SNR.png'), 6.5, 4.2);

%% 7) Recovered message at several noise levels
sel = [35 20 14 8];
f = figure('Name','FM 5 - noisy waveforms');
for k = 1:4
    mr = fm_receive(add_awgn_N0(s,Fs,W,sel(k)), Fs, fc, deltaF, W);
    q = t >= 0.1 & t < 0.108;
    subplot(4,1,k); plot((t(q)-0.1)*1e3, mr(q),'r', (t(q)-0.1)*1e3, m(q),'b'); grid on;
    title(sprintf('SNR_{BB} = %d dB (predetection %.1f dB): output SNR = %.1f dB', ...
        sel(k), sel(k)-10*log10(2*(betaDemo+1)), snr_out(m,mr,trim)));
    if k<4, set(gca,'XTickLabel',[]); end
end
xlabel('Time (ms)      blue: sent, red: recovered');
save_png(f, fullfile(out,'FM_Fig5_NoisyWaveforms.png'), 6.5, 5.4);

%% 8) Noise spectrum after the discriminator: expected to grow as f^2
[c0, ~, ~] = fm_modulate(zeros(size(m)), Fs, fc, 5, W, Ac);   % carrier only
[r0, N0] = add_awgn_N0(c0, Fs, W, 30); B = 2*6*W;
nd = fm_demodulate(fft_bandpass(r0,Fs,fc-B/2,fc+B/2), Fs, fc, 1, 0.45*Fs); % in Hz
M = 2000; K = floor(numel(nd)/M); win = 0.5*(1-cos(2*pi*(0:M-1)'/M));
S = zeros(M,1);
for k = 1:K, S = S + abs(fft(win.*nd((k-1)*M+(1:M)).')).^2; end
S = S/(K*Fs*sum(win.^2)); ff = (0:M-1)'*Fs/M; q = ff <= 30e3;
f = figure('Name','FM 6 - noise spectrum');
plot(ff(q)/1e3, S(q), 'b', ff(q)/1e3, (N0/Ac^2)*ff(q).^2.*(ff(q)<=B/2), 'r--', 'LineWidth',1.3); grid on; hold on;
yl = ylim; plot([W W]/1e3, yl, 'k:'); xlabel('Frequency (kHz)'); ylabel('S_n(f) (Hz^2/Hz)');
legend('Simulation','Theory: (N_0/A_c^2) f^2','Output LPF edge, W','Location','northwest');
save_png(f, fullfile(out,'FM_Fig6_NoisePSD.png'), 6.5, 2.8);
q = ff>=1e3 & ff<=20e3;
fprintf('Noise PSD, simulation/theory (1-20 kHz): %.3f\n', mean(S(q)./((N0/Ac^2)*ff(q).^2)));

%% 9) Which beta is best at a fixed transmitted power?
bv = [0.5 1 1.5 2 3 4 5]; lev = [14 18 24]; Z = zeros(numel(lev),numel(bv));
for a = 1:numel(lev)
    for b = 1:numel(bv)
        [sb,~,dF] = fm_modulate(m,Fs,fc,bv(b),W,Ac); v = 0;
        for r = 1:3, v = v + snr_out(m, fm_receive(add_awgn_N0(sb,Fs,W,lev(a)),Fs,fc,dF,W), trim)/3; end
        Z(a,b) = v;
    end
end
f = figure('Name','FM 7 - choice of beta');
plot(bv,Z(1,:),'ko-',bv,Z(2,:),'rs-',bv,Z(3,:),'b^-','LineWidth',1.3); grid on;
xlabel('Deviation ratio \beta'); ylabel('Output SNR (dB)');
legend('SNR_{BB} = 14 dB','18 dB','24 dB','Location','northwest');
save_png(f, fullfile(out,'FM_Fig7_BetaChoice.png'), 6.5, 2.8);
disp('Output SNR (dB); rows: SNR_BB = 14, 18, 24 dB; columns: beta ='); disp(bv); disp(round(Z*10)/10);
fprintf('Finished. Figures are saved in %s.\n', out);
