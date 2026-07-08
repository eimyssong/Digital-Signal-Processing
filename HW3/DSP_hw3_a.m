clc; clear; close all;

Wp = 0.25; Ws = 0.40; Rp = 1; As = 40;

[Nb, Wn] = buttord(Wp, Ws, Rp, As);
[bb, ab] = butter(Nb, Wn);

fprintf('Butterworth Order Nb = %d\n', Nb);