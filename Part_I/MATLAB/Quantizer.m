function [mq, indices, levels] = Quantizer(ms, quantType, L, mp, mu)
% QUANTIZER Uniform mid-rise or mu-law quantizer.
% quantType: 'uniform' or 'mulaw'
% L         : number of quantization levels (any integer >= 2; a power of 2 uses every code word)
% mp        : peak magnitude
% mu        : mu-law compression parameter (use 0 for uniform)

    if nargin < 5 || isempty(mu), mu = 0; end
    validateattributes(ms, {'numeric'}, {'vector','real','finite'});
    validateattributes(L,  {'numeric'}, {'scalar','integer','>=',2});
    validateattributes(mp, {'numeric'}, {'scalar','real','finite','positive'});
    validateattributes(mu, {'numeric'}, {'scalar','real','finite','nonnegative'});

    % A sample that sits exactly on a decision level (e.g. cos(pi/2) = 6e-17)
    % must not be sent up or down by floating-point round-off, so decisions
    % are made with a very small tolerance.
    tol = 1e-9;

    x = double(ms(:).');
    x = min(max(x, -mp), mp); % overload clipping

    if strcmpi(quantType, 'uniform') || mu == 0
        Delta = 2*mp/L;
        indices = floor((x + mp)/Delta + tol);
        indices = min(max(indices,0),L-1);
        levels = -mp + ((0:L-1)+0.5)*Delta; % mid-rise reconstruction levels
        mq = levels(indices+1);
    elseif strcmpi(quantType, 'mulaw')
        % Compress to [-1,1], uniformly quantize, then expand.
        xn = x/mp;
        yc = sign(xn).*log(1 + mu*abs(xn))/log(1+mu);
        Delta = 2/L;
        indices = floor((yc+1)/Delta + tol);
        indices = min(max(indices,0),L-1);
        yLevels = -1 + ((0:L-1)+0.5)*Delta;
        levels = sign(yLevels).*mp.*((1+mu).^abs(yLevels)-1)/mu;
        mq = levels(indices+1);
    else
        error('quantType must be ''uniform'' or ''mulaw''.');
    end

    mq = reshape(mq, size(ms));
    indices = reshape(indices, size(ms));
end
