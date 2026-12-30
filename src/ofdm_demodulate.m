function Y = ofdm_demodulate(rx, N, Ncp)
% Remove the cyclic prefix and return the subcarriers-by-symbols matrix.
    r = reshape(rx, N + Ncp, []);
    Y = fft(r(Ncp+1:end, :)) / sqrt(N);
end
