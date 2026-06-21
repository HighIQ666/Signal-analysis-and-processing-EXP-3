%% 实验 3.2：使用 FFT 实现卷积运算（完整版，幅度谱双边谱）
clear; close all; clc;

%% 参数初始化
fs = 1000; % 采样频率（用于画频率轴）
N_fft = 20000; % FFT 点数
f = (0:N_fft-1) * fs / N_fft; % 双边频率轴 (0 ~ fs)

%% ========== 第一组序列：x1 和 x2 ==========
% x1[n] : 0~4: n+1; 5~9: 10-n
x1 = zeros(1,10);
for n = 0:9
    if n <= 4
        x1(n+1) = n + 1;
    else
        x1(n+1) = 10 - n;
    end
end

% x2[n] : 0~5: 2^n; 6~11: -2^(n-6)
x2 = zeros(1,12);
for n = 0:11
    if n <= 5
        x2(n+1) = 2^n;
    else
        x2(n+1) = -2^(n-6);
    end
end

L1 = length(x1) + length(x2) - 1;
N_conv1 = 2^nextpow2(L1);

% 方法 1：FFT 法
X1_f = fft(x1, N_conv1);
X2_f = fft(x2, N_conv1);
Y_fft1 = real(ifft(X1_f .* X2_f));
y_fft1 = Y_fft1(1:L1);

% 方法 2：conv
y_conv1 = conv(x1, x2);

% 方法 3：cconv/circleconv
try
    y_cconv1 = cconv(x1, x2, L1);
catch
    y_cconv1 = circleconv(x1, x2, L1);
end

% 幅度谱（双边，补零至 N_fft 点）
mag_x1 = abs(fft(x1, N_fft));
mag_x2 = abs(fft(x2, N_fft));
mag_fft1 = abs(fft(y_fft1, N_fft));
mag_conv1 = abs(fft(y_conv1, N_fft));
mag_cconv1 = abs(fft(y_cconv1, N_fft));

%% ========== 第二组序列：x3 和 x4 ==========
% x3[n] : 0~6: 0.8^n; 7~11: n-3
x3 = zeros(1,12);
for n = 0:11
    if n <= 6
        x3(n+1) = 0.8^n;
    elseif n <= 11
        x3(n+1) = n - 3;
    end
end

% x4[n] : 0~4: n-1; 5~12: -0.6^(n-6)
x4 = zeros(1,13);
for n = 0:12
    if n <= 4
        x4(n+1) = n - 1;
    elseif n <= 12
        x4(n+1) = -0.6^(n-6);
    end
end

L2 = length(x3) + length(x4) - 1;
N_conv2 = 2^nextpow2(L2);

X3_f = fft(x3, N_conv2);
X4_f = fft(x4, N_conv2);
Y_fft2 = real(ifft(X3_f .* X4_f));
y_fft2 = Y_fft2(1:L2);

y_conv2 = conv(x3, x4);
try
    y_cconv2 = cconv(x3, x4, L2);
catch
    y_cconv2 = circleconv(x3, x4, L2);
end

mag_x3 = abs(fft(x3, N_fft));
mag_x4 = abs(fft(x4, N_fft));
mag_fft2 = abs(fft(y_fft2, N_fft));
mag_conv2 = abs(fft(y_conv2, N_fft));
mag_cconv2 = abs(fft(y_cconv2, N_fft));

%% ==================== 绘图（双边谱） ====================
%% 第一组 - 图 1：原始序列及其幅度谱（2 行 2 列，时域竖排，幅度谱双边）
figure('Name', '实验 3.2-组 1：原始序列 x1, x2（双边谱）', 'Position', [100, 500, 1000, 800]);
subplot(2,2,1);
stem(0:length(x1)-1, x1, 'filled', 'LineWidth', 1);
xlabel('n'); ylabel('x_1[n]'); title('序列 x_1[n]'); grid on;
subplot(2,2,3);
stem(0:length(x2)-1, x2, 'filled', 'LineWidth', 1);
xlabel('n'); ylabel('x_2[n]'); title('序列 x_2[n]'); grid on;
subplot(2,2,2);
plot(f, mag_x1, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('x_1[n] 幅度谱（双边）'); xlim([0, fs]); grid on;
subplot(2,2,4);
plot(f, mag_x2, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('x_2[n] 幅度谱（双边）'); xlim([0, fs]); grid on;

%% 第一组 - 图 2：三种卷积时域结果（3 行 1 列）
figure('Name', '实验 3.2-组 1：卷积时域对比', 'Position', [450, 500, 800, 900]);
subplot(3,1,1);
stem(0:length(y_fft1)-1, y_fft1, 'filled', 'LineWidth', 0.8);
xlabel('n'); ylabel('幅度'); title('FFT 法 线性卷积结果'); grid on;
subplot(3,1,2);
stem(0:length(y_conv1)-1, y_conv1, 'filled', 'LineWidth', 0.8);
xlabel('n'); ylabel('幅度'); title('conv 函数 直接卷积结果'); grid on;
subplot(3,1,3);
stem(0:length(y_cconv1)-1, y_cconv1, 'filled', 'LineWidth', 0.8);
xlabel('n'); ylabel('幅度'); title('cconv 圆周卷积结果'); grid on;

%% 第一组 - 图 3：三种卷积结果幅度谱对比（双边谱，3 行 1 列）
figure('Name', '实验 3.2-组 1：卷积幅度谱对比（双边）', 'Position', [800, 500, 800, 900]);
subplot(3,1,1);
plot(f, mag_fft1, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('FFT 法 卷积幅度谱（双边）'); xlim([0, fs]); grid on;
subplot(3,1,2);
plot(f, mag_conv1, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('conv 法 卷积幅度谱（双边）'); xlim([0, fs]); grid on;
subplot(3,1,3);
plot(f, mag_cconv1, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('cconv 法 卷积幅度谱（双边）'); xlim([0, fs]); grid on;

%% 第二组 - 图 4：原始序列及其幅度谱（2 行 2 列）
figure('Name', '实验 3.2-组 2：原始序列 x3, x4（双边谱）', 'Position', [100, 100, 1000, 800]);
subplot(2,2,1);
stem(0:length(x3)-1, x3, 'filled', 'LineWidth', 1);
xlabel('n'); ylabel('x_3[n]'); title('序列 x_3[n]'); grid on;
subplot(2,2,3);
stem(0:length(x4)-1, x4, 'filled', 'LineWidth', 1);
xlabel('n'); ylabel('x_4[n]'); title('序列 x_4[n]'); grid on;
subplot(2,2,2);
plot(f, mag_x3, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('x_3[n] 幅度谱（双边）'); xlim([0, fs]); grid on;
subplot(2,2,4);
plot(f, mag_x4, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('x_4[n] 幅度谱（双边）'); xlim([0, fs]); grid on;

%% 第二组 - 图 5：三种卷积时域结果（3 行 1 列）
figure('Name', '实验 3.2-组 2：卷积时域对比', 'Position', [450, 100, 800, 900]);
subplot(3,1,1);
stem(0:length(y_fft2)-1, y_fft2, 'filled', 'LineWidth', 0.8);
xlabel('n'); ylabel('幅度'); title('FFT 法 线性卷积结果'); grid on;
subplot(3,1,2);
stem(0:length(y_conv2)-1, y_conv2, 'filled', 'LineWidth', 0.8);
xlabel('n'); ylabel('幅度'); title('conv 函数 直接卷积结果'); grid on;
subplot(3,1,3);
stem(0:length(y_cconv2)-1, y_cconv2, 'filled', 'LineWidth', 0.8);
xlabel('n'); ylabel('幅度'); title('cconv 圆周卷积结果'); grid on;

%% 第二组 - 图 6：三种卷积结果幅度谱对比（双边谱，3 行 1 列）
figure('Name', '实验 3.2-组 2：卷积幅度谱对比（双边）', 'Position', [800, 100, 800, 900]);
subplot(3,1,1);
plot(f, mag_fft2, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('FFT 法 卷积幅度谱（双边）'); xlim([0, fs]); grid on;
subplot(3,1,2);
plot(f, mag_conv2, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('conv 法 卷积幅度谱（双边）'); xlim([0, fs]); grid on;
subplot(3,1,3);
plot(f, mag_cconv2, 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('幅度'); title('cconv 法 卷积幅度谱（双边）'); xlim([0, fs]); grid on;

disp('实验 3.2 完成，共生成 6 张图。');