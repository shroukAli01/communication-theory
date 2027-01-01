function y = ReconstructionFilter(xq, fs, ts, tFine, fc)
% RECONSTRUCTIONFILTER Windowed-sinc low-pass reconstruction.
% fc : cut-off frequency in Hz, default fs/2 (the edge of the Nyquist band).
% With fc = fs/2 the filter has gain 1/2 at the edge, so for a cosine sampled
% exactly at the Nyquist rate the line at fs/2 and its overlapping image add
% back to the original amplitude. The Blackman window (8 samples each side)
% makes the filter realisable and limits ringing.

    if nargin < 5 || isempty(fc), fc = fs/2; end
    validateattributes(fs, {'numeric'}, {'scalar','positive','finite'});
    validateattributes(fc, {'numeric'}, {'scalar','positive','finite','<=',fs/2});
    xq = xq(:).';
    ts = ts(:).';
    tFine = tFine(:).';
    if numel(xq) ~= numel(ts), error('xq and ts must have the same length.'); end

    y = zeros(size(tFine));
    halfWidth = 8/fs; % finite interpolation support on each side
    for n = 1:numel(ts)
        tau = tFine - ts(n);
        u = tau/halfWidth;
        win = zeros(size(u));
        inside = abs(u) <= 1;
        win(inside) = 0.42 + 0.5*cos(pi*u(inside)) + 0.08*cos(2*pi*u(inside));
        h = 2*fc*sinc(2*fc*tau).*win;
        y = y + xq(n)*h/fs;
    end
end
