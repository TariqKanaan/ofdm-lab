function p = theory_ber(name, ebn0dB)
% BER over flat Rayleigh fading, which each subcarrier sees when the CP is long enough.
    g = 10.^(ebn0dB/10);
    F = @(c) 0.5 * (1 - sqrt(c ./ (2 + c)));
    switch name
        case 'QPSK',  p = F(2*g);
        case '16QAM', p = 0.75*F(0.8*g) + 0.5*F(7.2*g) - 0.25*F(20*g);
        otherwise, error('Unknown modulation: %s', name);
    end
end
