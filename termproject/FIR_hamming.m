clc;
clear;
close all;

%% file reading (noisy)
filename1 = "noisy_60hz_hum-9조.wav";
[y1,Fs1] = audioread(filename1);

% stereo -> mono
if size(y1,2) == 2
    y1 = mean(y1,2);
end

%% FIR Bandstop Filter, Hamming Window
y_filtered = y1;
harmonics = [60 120 180 240 300 360 420];

order = 3000;
bw = 8;

for i = 1:length(harmonics)
    f0 = harmonics(i);
    Wn = [f0 - bw/2, f0 + bw/2] / (Fs1/2);
    b = fir1(order, Wn, 'stop', hamming(order+1));
    a = 1;
    y_filtered = filtfilt(b, a, y_filtered);
end

%% time-domain waveform (noisy)
info = audioinfo(filename1);
t1 = 0:seconds(1/Fs1):seconds(info.Duration);
t1 = t1(1:end-1);

subplot(2,2,1);
plot(t1,y1);
title('time-domain waveform (noisy)');
xlabel('Time');
ylabel('Audio Signal');

% freq-domain waveform (noisy)
N1 = length(y1);
Y1 = fft(y1);
k1 = 1:(N1/2);
w1 = 2*pi*k1/N1;

subplot(2,2,3);
plot(w1/pi, abs(Y1(1:N1/2)));
ylim([0 8000]);
xlabel('w/pi');
ylabel('|Y(k)|');
title('FFT Spectrum (noisy)');

%% filtered signal plotting
Y_filtered = fft(y_filtered);
subplot(2,2,2);
plot(t1,y_filtered);
title('time-domain waveform (filtered)');
xlabel('Time');
ylabel('Audio Signal');

subplot(2,2,4);
plot(w1/pi, abs(Y_filtered(1:N1/2)));
ylim([0 8000]);
xlabel('w/pi');
ylabel('|Y(k)|');
title('FFT Spectrum (filtered)');

%% sound output
disp('Playing noisy audio...');
sound(y1,Fs1);
pause(length(y1)/Fs1 + 1);

disp('Playing filtered audio...');
sound(y_filtered,Fs1);

audiowrite('filtered_output_fir_hamming.wav', y_filtered, Fs1);

%% SNR improvement
[y_clean, Fs_clean] = audioread("clean.wav");

if size(y_clean, 2) == 2
    y_clean = mean(y_clean, 2);
end

minLength = min([length(y_clean), length(y1), length(y_filtered)]);
y_clean = y_clean(1:minLength);
y1_cut = y1(1:minLength);
y_filt_cut = y_filtered(1:minLength);

noise_noisy = y1_cut - y_clean;
noise_filtered = y_filt_cut - y_clean;

snr_noisy = 10 * log10(sum(y_clean.^2) / sum(noise_noisy.^2));
snr_filtered = 10 * log10(sum(y_clean.^2) / sum(noise_filtered.^2));
snr_improvement = snr_filtered - snr_noisy;

fprintf(' Noisy Signal SNR      : %6.2f dB\n', snr_noisy);
fprintf(' Filtered Signal SNR   : %6.2f dB\n', snr_filtered);
fprintf('-----------------------------------------------------\n');
fprintf(' SNR Improvement       : %+6.2f dB\n', snr_improvement);