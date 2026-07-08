clc; clear;

Rp = 1;
As = 30;

wp = 0.3*pi;
ws = 0.5*pi;

%% Prewarp
Wp = 2*tan(wp/2);
Ws = 2*tan(ws/2);

%% Order
N = ceil( ...
    log10((10^(As/10)-1)/(10^(Rp/10)-1)) ...
    /(2*log10(Ws/Wp)));

%% Cutoff
Wc = Wp/(10^(Rp/10)-1)^(1/(2*N));

fprintf('N = %d\n',N);
fprintf('Wc = %.4f\n',Wc);

%% Analog Butterworth
[b,a] = butter(N,Wc,'s');

%% Bilinear Transform
[bz,az] = bilinear(b,a,1);

%% Frequency Response
[H,w] = freqz(bz,az,4096);

HdB = 20*log10(abs(H));

%% Plot
figure;
plot(w/pi,HdB,'LineWidth',2);
grid on;
hold on;

% specifications
yline(-Rp,'r--','-1 dB');
yline(-As,'k--','-30 dB');

xline(0.3,'g--','\omega_p');
xline(0.5,'m--','\omega_s');

xlabel('\omega/\pi');
ylabel('Magnitude (dB)');
title('Butterworth LPF');

axis([0 1 -80 5]);