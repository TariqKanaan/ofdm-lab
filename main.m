% OFDM over a multipath channel: cyclic prefix and channel equalisation.
% Run from the project root (MATLAB or GNU Octave, no toolboxes).
clear; close all; clc;
addpath('src');
if exist('rng') > 0, rng(1); else, rand('state', 1); randn('state', 1); end
if ~exist('figures', 'dir'), mkdir('figures'); end
if ~exist('results', 'dir'), mkdir('results'); end

p.N  = 64;    % subcarriers
p.L  = 9;     % channel taps (maximum delay of 8 samples)
p.Ns = 20;    % data symbols per frame, after one pilot symbol
nFrames = 4000;
ebn0 = 0:5:30;
cps  = [0 4 8 16];

%% Experiment 1: cyclic prefix length (perfect channel knowledge)
berCP = zeros(numel(cps), numel(ebn0));
berEst = zeros(3, numel(ebn0));
for c = 1:numel(cps)
    for k = 1:numel(ebn0)
        b = ofdm_ber('QPSK', cps(c), ebn0(k), nFrames, p);
        berCP(c,k) = b(1);
        if cps(c) == 16, berEst(:,k) = b(:); end     % experiment 2 uses CP = 16
    end
    fprintf('CP = %2d done\n', cps(c));
end

fid = fopen(fullfile('results', 'ofdm_results.csv'), 'w');
fprintf(fid, 'ebn0_db,cp0,cp4,cp8,cp16,cp16_ls,cp16_dft,theory\n');
for k = 1:numel(ebn0)
    row = [ebn0(k), berCP(:,k)', berEst(2,k), berEst(3,k), theory_ber('QPSK', ebn0(k))];
    fprintf(fid, '%d,%.4e,%.4e,%.4e,%.4e,%.4e,%.4e,%.4e\n', row);
    fprintf('%2d dB | CP0 %.2e  CP4 %.2e  CP8 %.2e  CP16 %.2e | LS %.2e  DFT %.2e | theory %.2e\n', row);
end
fclose(fid);

x = linspace(0, 30, 200);
f = figure('visible', 'off');
semilogy(ebn0, berCP(1,:), 'o-', ebn0, berCP(2,:), 's-', ebn0, berCP(3,:), '^-', ...
         ebn0, berCP(4,:), 'x', x, theory_ber('QPSK', x), '--');
grid on; xlabel('E_b/N_0 (dB)'); ylabel('Bit error rate');
title('Effect of the cyclic prefix length (QPSK)');
legend('CP = 0', 'CP = 4', 'CP = 8', 'CP = 16', 'Rayleigh theory', 'location', 'southwest');
save_figure(f, '3_ber_cyclic_prefix', [800 600]);

f = figure('visible', 'off');
semilogy(ebn0, berEst(1,:), 'o-', ebn0, berEst(2,:), 's-', ebn0, berEst(3,:), '^-');
grid on; xlabel('E_b/N_0 (dB)'); ylabel('Bit error rate');
title('Channel estimation (QPSK, CP = 16)');
legend('Perfect channel', 'Least squares', 'DFT-denoised', 'location', 'southwest');
save_figure(f, '4_ber_channel_estimation', [800 600]);

%% One channel realisation
if exist('rng') > 0, rng(7); else, rand('state', 7); randn('state', 7); end
h = multipath_channel(p.L);
H = fft(h, p.N);
f = figure('visible', 'off');
subplot(2,1,1); stem(0:p.L-1, abs(h)); grid on;
xlabel('Delay (samples)'); ylabel('|h|'); title('Channel impulse response');
subplot(2,1,2); plot(0:p.N-1, 20*log10(abs(H))); grid on;
xlabel('Subcarrier'); ylabel('|H| (dB)'); title('Frequency response');
save_figure(f, '1_channel', [800 600]);

%% Constellations, 16-QAM at Eb/N0 = 30 dB
bits = rand(4, p.N * p.Ns) > 0.5;
X = reshape(modulate(bits, '16QAM'), p.N, p.Ns);
N0 = 1 / (4 * 10^(30/10));
f = figure('visible', 'off');
names = {'Before equalisation (CP = 16)', 'Equalised, no CP', 'Equalised, CP = 16'};
cpv = [16 0 16]; eqv = [false true true];
for i = 1:3
    rx = filter(h, 1, ofdm_modulate(X, cpv(i)));
    rx = rx + sqrt(N0/2) * (randn(size(rx)) + 1i*randn(size(rx)));
    Y = ofdm_demodulate(rx, p.N, cpv(i));
    if eqv(i), Y = bsxfun(@rdivide, Y, H); end
    subplot(1,3,i); plot(real(Y(:)), imag(Y(:)), '.');
    axis([-2 2 -2 2]); axis square; grid on; title(names{i});
end
save_figure(f, '2_constellations', [1200 420]);
