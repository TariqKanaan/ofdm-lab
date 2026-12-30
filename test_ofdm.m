% Basic checks: run this file from the project root.
addpath('src');
p.N = 64; p.L = 9; p.Ns = 5;
bits = rand(2, p.N * p.Ns) > 0.5;
X = reshape(modulate(bits, 'QPSK'), p.N, p.Ns);

assert(norm(ofdm_demodulate(ofdm_modulate(X, 16), p.N, 16) - X, 'fro') < 1e-9);
disp('Modulator and demodulator are inverses: OK');

h = multipath_channel(p.L);
Y = ofdm_demodulate(filter(h, 1, ofdm_modulate(X, p.L-1)), p.N, p.L-1);
assert(norm(Y - bsxfun(@times, X, fft(h, p.N)), 'fro') < 1e-9);
disp('With CP >= L-1 each subcarrier has one complex gain: OK');

Y = ofdm_demodulate(filter(h, 1, ofdm_modulate(X, 0)), p.N, 0);
assert(norm(Y - bsxfun(@times, X, fft(h, p.N)), 'fro') > 1e-3);
disp('Without CP there is interference: OK');

p.Ns = 20;
b = ofdm_ber('QPSK', 16, 10, 3000, p);
assert(abs(b(1) / theory_ber('QPSK', 10) - 1) < 0.1);
disp('BER matches Rayleigh theory: OK');
