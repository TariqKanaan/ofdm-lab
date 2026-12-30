function bits = demodulate(r, name)
% Hard-decision demapper matching modulate.m.
    switch name
        case 'BPSK'
            bits = real(r) > 0;
        case 'QPSK'
            bits = [real(r) > 0; imag(r) > 0];
        case '16QAM'
            t = 2 / sqrt(10);
            bits = [real(r) > 0; abs(real(r)) < t; imag(r) > 0; abs(imag(r)) < t];
        otherwise
            error('Unknown modulation: %s', name);
    end
end
