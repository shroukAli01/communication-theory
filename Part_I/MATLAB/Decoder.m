function [mqhat, decodedIndices, decodedBits] = Decoder(wave, L, scheme, Nsamples, levels, sps)
% DECODER Recovers binary words and quantized sample values from line code.
% Inputs must match those used by Encoder.

    if nargin < 6 || isempty(sps), sps = 20; end
    nbits = ceil(log2(L) - 1e-10);   % must equal the Encoder's word length
    validateattributes(Nsamples, {'numeric'}, {'scalar','integer','positive'});
    expectedBits = Nsamples*nbits;
    if numel(wave) < expectedBits*sps
        error('Encoded waveform is shorter than expected.');
    end

    decodedBits = zeros(1, expectedBits);
    for k = 1:expectedBits
        q = (k-1)*sps + (1:sps);
        segment = wave(q);
        switch lower(strrep(scheme,'_','-'))
            case {'unipolar-nrz','unipolar'}
                decodedBits(k) = mean(segment) > 0.5;
            case {'polar-nrz','polar'}
                decodedBits(k) = mean(segment) > 0;
            case 'manchester'
                h = floor(sps/2);
                decodedBits(k) = mean(segment(1:h)) > mean(segment(h+1:end));
            otherwise
                error('Unknown line coding scheme.');
        end
    end

    decodedIndices = zeros(1,Nsamples);
    for k = 1:Nsamples
        word = decodedBits((k-1)*nbits+(1:nbits));
        value = 0;
        for b = 1:nbits
            value = 2*value + word(b);
        end
        decodedIndices(k) = min(value, L-1);
    end
    levels = levels(:).';
    mqhat = levels(decodedIndices+1);
end
