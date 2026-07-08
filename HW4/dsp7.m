clc; clear; close all;

%% Specifications
wp = 0.25*pi;
ws = 0.35*pi;

dp = 0.01;
ds = 0.001;

wc = (wp + ws)/2;

Dw = (ws - wp);      % transition width
A  = -20*log10(min(dp,ds));

%% ==========================================================
%% (a) Window Method
%% ==========================================================

% Table:
% Hamming : 53 dB (insufficient)
% Blackman: 74 dB (satisfies)

M_win = ceil(12*pi/Dw);     % Blackman approximation

% Type-I FIR => order must be even
if mod(M_win,2)==1
    M_win = M_win + 1;
end

b_win = fir1(M_win, wc/pi, blackman(M_win+1));

%% ==========================================================
%% (b) Kaiser Window Design
%% ==========================================================

if A > 50
    beta = 0.1102*(A-8.7);
elseif A >= 21
    beta = 0.5842*(A-21)^0.4 + 0.07886*(A-21);
else
    beta = 0;
end

M_kaiser = ceil((A-8)/(2.285*Dw));

% Type-I FIR
if mod(M_kaiser,2)==1
    M_kaiser = M_kaiser + 1;
end

b_kaiser = fir1(M_kaiser, wc/pi, ...
               kaiser(M_kaiser+1,beta));

%% ==========================================================
%% (c) Parks-McClellan
%% ==========================================================

f = [wp ws]/pi;
a = [1 0];
dev = [dp ds];

[n_pm,fo,ao,w] = firpmord(f,a,dev);

% Type-I FIR
if mod(n_pm,2)==1
    n_pm = n_pm + 1;
end

b_pm = firpm(n_pm,fo,ao,w);

M_pm = n_pm;

%% ==========================================================
%% Frequency Responses
%% ==========================================================

Nfft = 8192;

[Hwin,w]    = freqz(b_win,1,Nfft);
[Hkai,~]    = freqz(b_kaiser,1,Nfft);
[Hpm,~]     = freqz(b_pm,1,Nfft);

mag_win = 20*log10(abs(Hwin)+eps);
mag_kai = 20*log10(abs(Hkai)+eps);
mag_pm  = 20*log10(abs(Hpm)+eps);

%% ==========================================================
%% Plot Overlay
%% ==========================================================

figure;

plot(w/pi,mag_win,'LineWidth',1.5); hold on;
plot(w/pi,mag_kai,'LineWidth',1.5);
plot(w/pi,mag_pm,'LineWidth',1.5);

grid on;
xlabel('\omega/\pi');
ylabel('Magnitude (dB)');

title('Comparison of FIR Lowpass Designs');

legend('Blackman Window',...
       'Kaiser Window',...
       'Parks-McClellan',...
       'Location','SouthWest');

axis([0 1 -120 5]);

%% ==========================================================
%% Actual Ripple Measurements
%% ==========================================================

pass_idx = (w <= wp);
stop_idx = (w >= ws);

% ----- Window
Ap_win = max(abs(abs(Hwin(pass_idx))-1));
As_win = max(abs(Hwin(stop_idx)));

% ----- Kaiser
Ap_kai = max(abs(abs(Hkai(pass_idx))-1));
As_kai = max(abs(Hkai(stop_idx)));

% ----- PM
Ap_pm = max(abs(abs(Hpm(pass_idx))-1));
As_pm = max(abs(Hpm(stop_idx)));

%% ==========================================================
%% Result Table
%% ==========================================================

fprintf('\n');
fprintf('-------------------------------------------------------------\n');
fprintf('Method              Length(M)    Pass Ripple     Stop Ripple\n');
fprintf('-------------------------------------------------------------\n');

fprintf('Blackman Window     %4d        %.5f        %.5e\n',...
    M_win,Ap_win,As_win);

fprintf('Kaiser Window       %4d        %.5f        %.5e\n',...
    M_kaiser,Ap_kai,As_kai);

fprintf('Parks-McClellan     %4d        %.5f        %.5e\n',...
    M_pm,Ap_pm,As_pm);

fprintf('-------------------------------------------------------------\n');