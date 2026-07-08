clc; clear;

Rp = 1;
As = 30;

wp = 0.3*pi;
ws = 0.5*pi;

%% =========================
%% Design #1 : Prewarped
%% =========================

Wp1 = 2*tan(wp/2);
Ws1 = 2*tan(ws/2);

N1 = ceil( ...
    log10((10^(As/10)-1)/(10^(Rp/10)-1)) ...
    /(2*log10(Ws1/Wp1)));

Wc1 = Wp1/(10^(Rp/10)-1)^(1/(2*N1));

[b1,a1] = butter(N1,Wc1,'s');
[bz1,az1] = bilinear(b1,a1,1);

[H1,w] = freqz(bz1,az1,4096);

%% =========================
%% Design #2 : No Prewarp
%% =========================

Wp2 = wp;
Ws2 = ws;

N2 = ceil( ...
    log10((10^(As/10)-1)/(10^(Rp/10)-1)) ...
    /(2*log10(Ws2/Wp2)));

Wc2 = Wp2/(10^(Rp/10)-1)^(1/(2*N2));

[b2,a2] = butter(N2,Wc2,'s');
[bz2,az2] = bilinear(b2,a2,1);

[H2,~] = freqz(bz2,az2,4096);

%% =========================
%% Overlay Plot
%% =========================

figure;

plot(w/pi,20*log10(abs(H1)), ...
    'LineWidth',2);

hold on;

plot(w/pi,20*log10(abs(H2)), ...
    '--','LineWidth',2);

grid on;

yline(-Rp,'r--');
yline(-As,'k--');

xline(0.3,'g--');
xline(0.5,'g--');

legend('Prewarped','No Prewarp');

xlabel('\omega/\pi');
ylabel('Magnitude (dB)');

title('Butterworth LPF: Prewarp vs No Prewarp');