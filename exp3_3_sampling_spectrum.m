%% 实验 3.3：使用 FFT 观察采样信号频谱（双边谱版本）
clear; close all; clc;

%% 参数定义
f1 = 5; f2 = 9;
t_total = 30; % 观察时间 30 秒

%% ========== 第一部分：不同采样率下的频谱分析（双边谱）==========
fs_set = [5, 15, 40];
N_points = 128;

figure('Name', '实验 3.3-图 1：不同采样率对比（双边谱）', 'Position', [100, 100, 1000, 900]);

for i = 1:3
    fs = fs_set(i);
    t = 0:1/fs:t_total - 1/fs;
    x = sin(2*pi*f1*t) + sin(2*pi*f2*t);
    x_sample = x(1:min(N_points, length(t)));
    t_plot = (0:length(x_sample)-1) / fs;
    
    % FFT（不做单边截断，显示全部）
    X = fft(x_sample);
    mag = abs(X);
    f_axis = (0:length(x_sample)-1) * fs / length(x_sample); % 双边频率轴
    
    % 时域（左列）
    subplot(3,2,2*i-1);
    stem(t_plot, x_sample, 'filled', 'LineWidth', 0.5);
    xlabel('时间 (s)'); ylabel('幅度');
    title(sprintf('采样率 fs = %d Hz, 时域', fs));
    grid on;
    
    % 双边幅度谱（右列）
    subplot(3,2,2*i);
    plot(f_axis, mag, 'LineWidth', 1);
    xlabel('频率 (Hz)'); ylabel('幅度');
    title(sprintf('采样率 fs = %d Hz, 幅度谱（双边）', fs));
    xlim([0, fs]);
    grid on;
end

%% ========== 第二部分：补零与直接采样对比（双边谱） ==========
fs = 60;
t = 0:1/fs:t_total - 1/fs;
x_full = sin(2*pi*f1*t) + sin(2*pi*f2*t);

% 64 点补零到 128 点
x_64 = x_full(1:64);
x_64_zero = [x_64, zeros(1, 64)];
t_64_zero = (0:127) / fs;
X_64_zero = fft(x_64_zero);
mag_64_zero = abs(X_64_zero);
f_axis_64 = (0:127) * fs / 128;

% 直接 128 点
x_128 = x_full(1:128);
t_128 = (0:127) / fs;
X_128 = fft(x_128);
mag_128 = abs(X_128);
f_axis_128 = (0:127) * fs / 128;

% 绘图：2 行 2 列
figure('Name', '实验 3.3-图 2：补零与直接采样对比（双边谱）', 'Position', [200, 100, 1000, 800]);

% 左列：时域
subplot(2,2,1);
stem(t_64_zero, x_64_zero, 'filled', 'LineWidth', 0.5);
xlabel('时间 (s)'); ylabel('幅度');
title('64 点采样 + 补零到 128 点 (时域)');
xlim([0, 128/fs]); grid on;

subplot(2,2,3);
stem(t_128, x_128, 'filled', 'LineWidth', 0.5);
xlabel('时间 (s)'); ylabel('幅度');
title('直接 128 点采样 (时域)');
xlim([0, 128/fs]); grid on;

% 右列：双边幅度谱
subplot(2,2,2);
plot(f_axis_64, mag_64_zero, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度');
title('64 点补零到 128 点 幅度谱（双边）');
xlim([0, fs]); grid on;

subplot(2,2,4);
plot(f_axis_128, mag_128, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度');
title('直接 128 点采样 幅度谱（双边）');
xlim([0, fs]); grid on;

disp('实验 3.3 完成，共生成 2 张图。');