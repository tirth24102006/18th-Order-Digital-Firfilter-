d = load('fir_out.txt');
t = d(:,1);
x = d(:,2);
y = d(:,3);
figure(1);
plot(t, x, 'r.-');
title('Input = low tone + high tone');
xlabel('Time (ns)');
ylabel('Amplitude');
figure(2);
plot(t, y, 'r.-');
title('Output: only the low tone remains');
xlabel('Time (ns)');
ylabel('Amplitude');

% code with cla and booth 

d = load('fir_out2.txt');
y = d(:,3);
figure(3);
plot(t, y, 'r.-');
title('Output: only the low tone remains');
xlabel('Time (ns)');
ylabel('Amplitude');

% code with fifo 

d = load('fir_out1.txt');
y = d(:,3);
figure(4);
plot(t, y, 'r.-');
title('Output: only the low tone remains');
xlabel('Time (ns)');
ylabel('Amplitude');

% with delay 

d = load('fir_out3.txt');
y = d(:,3);
figure(5);
plot(t, y, 'r.-');
title('Output: only the low tone remains');
xlabel('Time (ns)');
ylabel('Amplitude');

% 8 bit 

d = load('fir_out812.txt');
y = d(:,3);
figure(6);
plot(t, y, 'r.-');
title('Output: 8 bit Quantized');
xlabel('Time (ns)');
ylabel('Amplitude');

% 12 bit

d = load('fir_out812.txt');
z = d(:,4);
figure(7);
plot(t, z, 'r.-');
title('Output: 12 bit Quantized');
xlabel('Time (ns)');
ylabel('Amplitude');