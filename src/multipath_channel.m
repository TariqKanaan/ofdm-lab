function h = multipath_channel(L)
% Random L-tap Rayleigh channel, exponential power delay profile, unit mean power.
    p = exp(-(0:L-1)' / 3);
    p = p / sum(p);
    h = sqrt(p/2) .* (randn(L,1) + 1i*randn(L,1));
end
