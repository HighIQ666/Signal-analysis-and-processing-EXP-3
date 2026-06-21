%% 实验 3.1：使用 FFT 分析典型信号频谱（符合验收要求）
clear; close all; clc;
fs = 1000; N = 10000;
f = (0:N-1) * fs / N; % 双边谱频率轴（0 ~ fs）

% 构造三角波 x1 (长度20)
x1 = zeros(1,20);
for n = 0:19
    if n <= 4, x1(n+1)=n+1;
    elseif n<=8, x1(n+1)=9-n;
    end
end

% 构造矩形波 x2
x2 = zeros(1,20);
for n = 0:19
    if n <= 6, x2(n+1)=1;
    end
end

% FFT
X1 = fft(x1, N);
X2 = fft(x2, N);
mag1 = abs(X1); phase1 = angle(X1);
mag2 = abs(X2); phase2 = angle(X2);

% 绘图：3 行 2 列
figure('Name', '三角波与矩形波频谱分析（双边谱）', 'Position', [100,100,1200,900]);

% 第 1 列：三角波
subplot(3,2,1);
stem(0:length(x1)-1, x1, 'filled');
xlabel('n'); ylabel('x_1[n]'); title('三角波时域'); grid on;

subplot(3,2,3);
plot(f, mag1);
xlabel('频率 (Hz)'); ylabel('|X_1|'); title('三角波幅度谱（双边）'); grid on;
xlim([0 fs]);

subplot(3,2,5);
plot(f, phase1);
xlabel('频率 (Hz)'); ylabel('相位 (rad)'); title('三角波相位谱（双边）'); grid on;
xlim([0 fs]);

% 第 2 列：矩形波
subplot(3,2,2);
stem(0:length(x2)-1, x2, 'filled');
xlabel('n'); ylabel('x_2[n]'); title('矩形波时域'); grid on;

subplot(3,2,4);
plot(f, mag2);
xlabel('频率 (Hz)'); ylabel('|X_2|'); title('矩形波幅度谱（双边）'); grid on;
xlim([0 fs]);

subplot(3,2,6);
plot(f, phase2);
xlabel('频率 (Hz)'); ylabel('相位 (rad)'); title('矩形波相位谱（双边）'); grid on;
xlim([0 fs]);

disp('实验 3.1 完成，生成一张图。');