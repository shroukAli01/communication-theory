function value = snr_out(reference, estimate, trimFraction)
% SNR_OUT Computes output SNR after discarding edge transients.
    if nargin<3 || isempty(trimFraction), trimFraction=0.05; end
    x=reference(:); y=estimate(:);
    N=min(numel(x),numel(y)); x=x(1:N); y=y(1:N);
    k=floor(trimFraction*N);
    if 2*k>=N, error('trimFraction leaves no samples for SNR calculation.'); end
    x=x(k+1:N-k); y=y(k+1:N-k);
    % Remove DC offset from the estimate; do not fit gain.
    y=y-mean(y);
    e=x-y;
    value=10*log10(sum((x-mean(x)).^2)/max(sum(e.^2),eps));
end
