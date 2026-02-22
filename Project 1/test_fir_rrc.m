rtl = load('fir_impulse_output.txt');

% Chia lại scale
rtl_scaled = rtl / 2^14;

stem(rtl_scaled)
hold on
stem(rrc_fixed)