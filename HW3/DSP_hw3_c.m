clc; clear; close all;

Wp = 0.25; Ws = 0.40; Rp = 1; As = 40;

[Nb, Wn] = buttord(Wp, Ws, Rp, As);
[bb, ab] = butter(Nb, Wn);

[N1, Wn1] = cheb1ord(Wp, Ws, Rp, As);
[bc1, ac1] = cheby1(N1, Rp, Wn1);

[Hb, w] = freqz(bb, ab, 2048);
[Hc1, ~] = freqz(bc1, ac1, 2048);

figure;
plot(w/pi, 20*log10(abs(Hb)), 'LineWidth', 1.5);
hold on;
plot(w/pi, 20*log10(abs(Hc1)), 'LineWidth', 1.5);
grid on;

xlabel('Normalized frequency \omega / \pi');
ylabel('Magnitude (dB)');
title('Butterworth vs Chebyshev Type I Lowpass Filters');
legend('Butterworth', 'Chebyshev Type I');
axis([0 1 -80 5]);

xline(Wp, '--k', '\omega_p', 'LabelOrientation', 'horizontal', 'HandleVisibility', 'off');
xline(Ws, '--k', '\omega_s', 'LabelOrientation', 'horizontal', 'HandleVisibility', 'off');
yline(-Rp, '--r', '-Rp', 'HandleVisibility', 'off');
yline(-As, '--g', '-As', 'HandleVisibility', 'off');