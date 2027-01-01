function [wave, tw, bits] = Encoder(indices, L, scheme, sps)
% ENCODER Converts quantizer indices to binary words and line-coded waveform.
% scheme: 'unipolar-nrz', 'polar-nrz', or 'manchester'
% sps   : samples per bit in the plotted waveform (default 20)

    if nargin < 4 || isempty(sps), sps = 20; end
    validateattributes(L, {'numeric'}, {'scalar','integer','>=',2});
    validateattributes(sps, {'numeric'}, {'scalar','integer','>=',4});

    idx = indices(:);
    if any(idx < 0 | idx > L-1 | idx ~= round(idx))
        error('indices must be integers between 0 and L-1.');
    end
    nbits = ceil(log2(L) - 1e-10);   % bits per sample
    bits = zeros(1, numel(idx)*nbits);
    p = 1;
    for k = 1:numel(idx)
        word = dec2bin(idx(k), nbits) - '0';
        bits(p:p+nbits-1) = word;
        p = p + nbits;
    end

    wave = zeros(1, numel(bits)*sps);
    for k = 1:numel(bits)
        q = (k-1)*sps + (1:sps);
        switch lower(strrep(scheme,'_','-'))
            case {'unipolar-nrz','unipolar'}
                wave(q) = bits(k);
            case {'polar-nrz','polar'}
                wave(q) = 2*bits(k)-1;
            case 'manchester'
                h = floor(sps/2);
                if bits(k)==1
                    wave(q(1:h)) = 1;
                    wave(q(h+1:end)) = -1;
                else
                    wave(q(1:h)) = -1;
                    wave(q(h+1:end)) = 1;
                end
            otherwise
                error('Unknown line coding scheme.');
        end
    end
    tw = (0:numel(wave)-1)/sps;      % time in bit periods; multiply by Tb for seconds
end
