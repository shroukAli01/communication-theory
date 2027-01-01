function A = line_spectrum(x, t, f)
% LINE_SPECTRUM Two-sided amplitude spectrum of samples x(t) at frequencies f:
%   A(f) = | (1/N) * sum x(n) exp(-j 2 pi f t_n) |
% A cosine of amplitude A0 appears as two lines of height A0/2.
    x = x(:).'; t = t(:).';
    A = zeros(size(f));
    for k = 1:numel(f)
        A(k) = abs(sum(x.*exp(-1i*2*pi*f(k)*t)))/numel(x);
    end
end
