function s = modulate(bits, name)
% Map a k-by-N bit matrix to N Gray-coded symbols with unit average energy.
    b = double(bits);
    switch name
        case 'BPSK'
            s = 2*b(1,:) - 1;
        case 'QPSK'
            s = ((2*b(1,:) - 1) + 1i*(2*b(2,:) - 1)) / sqrt(2);
        case '16QAM'
            % per axis: 00 -> -3, 01 -> -1, 11 -> +1, 10 -> +3
            level = @(sgn, inner) (2*sgn - 1) .* (3 - 2*inner);
            s = (level(b(1,:), b(2,:)) + 1i*level(b(3,:), b(4,:))) / sqrt(10);
        otherwise
            error('Unknown modulation: %s', name);
    end
end
