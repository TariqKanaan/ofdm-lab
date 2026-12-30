function k = bits_per_symbol(name)
    switch name
        case 'BPSK',  k = 1;
        case 'QPSK',  k = 2;
        case '16QAM', k = 4;
        otherwise, error('Unknown modulation: %s', name);
    end
end
