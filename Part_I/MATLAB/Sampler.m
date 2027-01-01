function [ts, ms] = Sampler(m, fs, T, t0)
% SAMPLER Samples a continuous-time signal represented by a function handle.
% [ts, ms] = Sampler(m, fs, T, t0)
% m  : function handle, e.g. @(t) 5*cos(2*pi*10*t)
% fs : sampling frequency in Hz
% T  : duration in seconds
% t0 : optional start time (default 0)

    if nargin < 4 || isempty(t0), t0 = 0; end
    if ~isa(m, 'function_handle')
        error('m must be a function handle, for example @(t) cos(2*pi*t).');
    end
    validateattributes(fs, {'numeric'}, {'scalar','real','finite','positive'});
    validateattributes(T,  {'numeric'}, {'scalar','real','finite','positive'});
    validateattributes(t0, {'numeric'}, {'scalar','real','finite'});

    N  = max(1, ceil(T*fs - 1e-9));  % samples with t0 <= t < t0+T
    ts = t0 + (0:N-1)/fs;
    ms = m(ts);
    if isscalar(ms), ms = ms*ones(size(ts)); end   % constant signals
    ms = reshape(ms, size(ts));

    if any(~isfinite(ms))
        error('The source signal returned NaN or Inf values.');
    end
end
