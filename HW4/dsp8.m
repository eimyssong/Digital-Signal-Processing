clc; clear; close all;

%% Specifications
wp = 0.25*pi;
ws = 0.35*pi;

dp = 0.01;
ds = 0.001;

wc = (wp+ws)/2;
Dw = ws-wp;

%% =====================================================
%% (a) Window Method (Blackman)
%% =====================================================

fprintf('\n');
fprintf('========================================\n');
fprintf('(a) Window Method\n');
fprintf('========================================\n');

As_req = -20*log10(ds);

fprintf('Required stopband attenuation = %.2f dB\n',As_req);
fprintf('Selected Window : Blackman (74 dB)\n');

M_win = ceil(12*pi/Dw);

if mod(M_win,2)==1
    M_win = M_win+1;
end

fprintf('Filter Length M = %d\n',M_win);
fprintf('Cutoff frequency wc = %.3f*pi\n',wc/pi);

b_win = fir1(M_win,wc/pi,blackman(M_win+1));

%% =====================================================
%% (b) Kaiser Window
%% =====================================================

fprintf('\n');
fprintf('========================================\n');
fprintf('(b) Kaiser Window Design\n');
fprintf('========================================\n');

A = -20*log10(min(dp,ds));

if A > 50
    beta = 0.1102*(A-8.7);
elseif A >= 21
    beta = 0.5842*(A-21)^0.4 + 0.07886*(A-21);
else
    beta = 0;
end

M_kaiser = ceil((A-8)/(2.285*Dw));

if mod(M_kaiser,2)==1
    M_kaiser = M_kaiser+1;
end

fprintf('Effective attenuation A = %.2f dB\n',A);
fprintf('Beta = %.4f\n',beta);
fprintf('Minimum Filter Length M = %d\n',M_kaiser);

b_kaiser = fir1(M_kaiser,...
                wc/pi,...
                kaiser(M_kaiser+1,beta));

%% =====================================================
%% (c) Parks-McClellan
%% =====================================================

fprintf('\n');
fprintf('========================================\n');
fprintf('(c) Parks-McClellan Design\n');
fprintf('========================================\n');

f = [wp ws]/pi;
a = [1 0];
dev = [dp ds];

[n_pm,fo,ao,w] = firpmord(f,a,dev);

if mod(n_pm,2)==1
    n_pm = n_pm+1;
end

fprintf('Required Filter Length M = %d\n',n_pm);

b_pm = firpm(n_pm,fo,ao,w);

%% =====================================================
%% (d) Comparison Plot
%% =====================================================

Nfft = 8192;

[H1,w] = freqz(b_win,1,Nfft);
[H2,~] = freqz(b_kaiser,1,Nfft);
[H3,~] = freqz(b_pm,1,Nfft);

figure;
plot(w/pi,20*log10(abs(H1)+eps),'LineWidth',1.5);
hold on;
plot(w/pi,20*log10(abs(H2)+eps),'LineWidth',1.5);
plot(w/pi,20*log10(abs(H3)+eps),'LineWidth',1.5);

grid on;
xlabel('\omega/\pi');
ylabel('Magnitude (dB)');
title('FIR Lowpass Filter Comparison');

legend('Blackman',...
       'Kaiser',...
       'Parks-McClellan',...
       'Location','SouthWest');

axis([0 1 -120 5]);