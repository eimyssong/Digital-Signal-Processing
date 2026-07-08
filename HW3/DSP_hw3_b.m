clc; clear; close all;

Wp = 0.25; Ws = 0.40; Rp = 1; As = 40;

[N1, Wn1] = cheb1ord(Wp, Ws, Rp, As);
[bc1, ac1] = cheby1(N1, Rp, Wn1);

fprintf('Chebyshev Type I Order N1 = %d\n', N1);