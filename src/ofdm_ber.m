function ber = ofdm_ber(name, Ncp, ebn0dB, nFrames, p)
% BER of an OFDM link over a multipath channel with one-tap equalisation.
% Returns [perfect CSI, least-squares estimate, DFT-denoised estimate].
    k = bits_per_symbol(name);
    N0 = 1 / (k * 10^(ebn0dB/10));
    pilot = modulate(rand(2, p.N) > 0.5, 'QPSK').';      % known training symbol
    err = zeros(1, 3);
    for f = 1:nFrames
        h = multipath_channel(p.L);                      % constant over one frame
        bits = rand(k, p.N * p.Ns) > 0.5;
        X = reshape(modulate(bits, name), p.N, p.Ns);
        tx = ofdm_modulate([pilot X], Ncp);
        rx = filter(h, 1, tx);                           % multipath
        rx = rx + sqrt(N0/2) * (randn(size(rx)) + 1i*randn(size(rx)));
        Y = ofdm_demodulate(rx, p.N, Ncp);

        Hls = Y(:,1) ./ pilot;                           % least squares
        g = ifft(Hls);
        g(p.L+1:end) = 0;                                % keep the first L taps only
        H = [fft(h, p.N), Hls, fft(g)];

        for m = 1:3
            Z = bsxfun(@rdivide, Y(:,2:end), H(:,m));    % one-tap equaliser
            wrong = demodulate(Z(:).', name) ~= bits;
            err(m) = err(m) + sum(wrong(:));
        end
    end
    ber = err / (nFrames * numel(bits));
end
