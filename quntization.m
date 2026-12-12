clc;
clear;
close all;

h = [0.0354 0 -0.0455 0 0.0637 0 -0.1061 0 0.3183 0.5 0.3183 0 -0.1061 0 0.0637 0 -0.0455 0 0.0354];

bits = [16 12 8];
colors = ['r' 'g' 'b'];

[H0, w] = freqz(h, 1, 1024);
figure;
plot(w/pi, 20*log10(abs(H0)), 'k', 'LineWidth', 2);
hold on;

stop_index = find(w/pi >= 0.6);

for i = 1:3
    B = bits(i);
    hq = round(h * 2^(B-1)) / 2^(B-1);
    [Hq, w] = freqz(hq, 1, 1024);
    Hq_dB = 20*log10(abs(Hq) + 1e-10);
    plot(w/pi, Hq_dB, colors(i));
    atten = max(Hq_dB(stop_index));
    fprintf('%d bit : stop band attenuation = %.2f dB\n', B, -atten);
end

grid on;
xlabel('Normalized Frequency (x\pi rad/sample)');
ylabel('Magnitude (dB)');
title('Magnitude Response of FIR Filter');
legend('Original', '16 bit', '12 bit', '8 bit');
ylim([-120 5]);