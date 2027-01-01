function BW = occupied_bw(x, Fs, fc, fraction)
% OCCUPIED_BW Symmetric bandwidth around fc that holds the requested
% fraction of the signal power (default 98%).
    if nargin<4 || isempty(fraction), fraction = 0.98; end
    x = x(:); N = numel(x); df = Fs/N;
    P = abs(fft(x)).^2; P = P(1:floor(N/2)+1);     % positive frequencies
    k0 = round(fc/df) + 1;                         % carrier bin
    kmax = min(k0-1, numel(P)-k0);
    pairs = [P(k0); P(k0+(1:kmax)') + P(k0-(1:kmax)')];
    k = find(cumsum(pairs) >= fraction*sum(P), 1, 'first');
    if isempty(k), k = kmax+1; end
    BW = 2*(k-1)*df;
end
