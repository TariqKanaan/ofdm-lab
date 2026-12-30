function tx = ofdm_modulate(X, Ncp)
% X: subcarriers-by-symbols matrix. Returns the serial time signal with cyclic prefix.
    N = size(X, 1);
    x = ifft(X) * sqrt(N);                       % unitary scaling
    x = [x(N-Ncp+1:N, :); x];                    % prefix = copy of the symbol tail
    tx = x(:);
end
