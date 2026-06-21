%% 实验 3.4：音乐趣味小实验（春日影 - 降B大调）
% 生成三首乐曲，绘制时域波形、幅度谱、相位谱及包络图
clear; clc; close all;

%% 参数设置
fs = 8000;
A = 1;

% 降B大调频率表（显式）
freq_map = containers.Map;
freq_map('0') = 0;          % 休止符
freq_map('1') = 233.08;     % Bb3
freq_map('2') = 261.63;     % C4
freq_map('3') = 293.66;     % D4
freq_map('4') = 311.13;     % Eb4
freq_map('5') = 349.23;     % F4
freq_map('6') = 392.00;     % G4
freq_map('7') = 440.00;     % A4
freq_map('1''') = 466.16;   % Bb4
freq_map('2''') = 523.25;   % C5
freq_map('3''') = 587.33;   % D5
freq_map('4''') = 622.25;   % Eb5
freq_map('5''') = 698.46;   % F5
freq_map('6''') = 784.00;   % G5
freq_map('7''') = 880.00;   % A5
freq_map('1.') = 116.54;    % Bb2
freq_map('2.') = 130.81;    % C3
freq_map('3.') = 146.83;    % D3
freq_map('4.') = 155.56;    % Eb3
freq_map('5.') = 174.61;    % F3
freq_map('6.') = 196.00;    % G3
freq_map('7.') = 220.00;    % A3

%% 乐谱数据（前奏+主歌，时长已×2）
prelude = {
    "3'", 1.000; "2'", 0.500; "1'", 1.000; "2'", 0.500;
    "3'", 0.750; "4'", 0.250; "3'", 0.500; "2'", 1.500;
    "3'", 1.000; "2'", 0.500; "1'", 1.000; "2'", 0.500;
    "3'", 0.750; "4'", 0.250; "3'", 0.500; "2'", 1.500;
    "3'", 1.000; "2'", 0.500; "1'", 1.000; "2'", 0.500;
    "3'", 0.750; "4'", 0.250; "3'", 0.500; "2'", 1.500;
    "3'", 1.000; "2'", 0.500; "1'", 1.000; "2'", 0.500;
    "3'", 0.750; "4'", 0.250; "3'", 0.500; "2'", 1.500;
    "1",  0.250; "2",  0.250;
};
verse = {
    "3", 0.500; "3", 0.500; "2", 0.500; "4", 0.500;
    "3", 0.500; "2", 0.500; "2", 0.500; "2", 0.500;
    "1", 0.250; "1", 0.250; "4", 0.500; "3", 0.500;
    "2", 0.500; "2", 1.000; "1", 0.250; "2", 0.250;
    "3", 1.500; "0", 1.500; "3", 0.500; "5", 0.500;
    "1'",0.250; "7", 0.250; "7", 1.000; "1'",0.500;
    "7", 1.000; "1'",0.500; "7", 0.250; "6", 0.250;
    "5", 1.000; "5", 0.500; "2", 0.500; "4", 0.500;
    "4", 1.000; "3", 0.500; "3", 1.000; "5.",0.500;
    "4", 0.500; "3", 0.500; "2", 0.500; "3", 1.000;
    "5", 0.250; "1", 1.500; "0", 1.000; "1", 0.500;
    "2", 0.500; "1", 0.750; "1", 0.250; "1", 0.500;
    "5", 0.500; "1", 0.500; "4", 1.000; "3", 0.500;
    "2", 0.500; "1", 0.500; "1", 0.500;
};
music_notes = [prelude; verse];
num_notes = size(music_notes,1);

%% ADSR 包络参数（自动适应短音符）
attackTime  = 0.05;
decayTime   = 0.10;
sustainLevel= 0.70;
releaseTime = 0.15;

%% ========== 生成音频 ==========
% 辅助函数：带自适应压缩的 ADSR 包络
function env = adsr_envelope(total_samples, fs, att, dec, sus, rel)
    nA = round(att*fs); nD = round(dec*fs); nR = round(rel*fs);
    total_fixed = nA + nD + nR;
    if total_fixed > total_samples
        ratio = total_samples / total_fixed;
        nA = max(1, round(nA*ratio));
        nD = max(1, round(nD*ratio));
        nR = max(1, round(nR*ratio));
        nS = total_samples - nA - nD - nR;
        if nS < 0
            nA = max(1, round(total_samples*0.3));
            nD = max(1, round(total_samples*0.3));
            nR = total_samples - nA - nD;
            if nR < 0, nR=0; nA=total_samples; end
            nS = 0;
        end
    else
        nS = total_samples - total_fixed;
    end
    env = [linspace(0,1,nA), linspace(1,sus,nD), sus*ones(1,nS), linspace(sus,0,nR)];
    % 长度校正
    if length(env) > total_samples
        env = env(1:total_samples);
    elseif length(env) < total_samples
        env = [env, zeros(1, total_samples-length(env))];
    end
end

% ---- 1. 纯基波无包络 ----
y_pure = [];
for i=1:num_notes
    f = freq_map(music_notes{i,1});
    dur = music_notes{i,2};
    N = round(dur*fs);
    t = (0:N-1)/fs;
    if f==0
        seg = zeros(1,N);
    else
        seg = A*sin(2*pi*f*t);
    end
    y_pure = [y_pure, seg];
end
audiowrite('4-3.wav', y_pure, fs);
disp('4-3.wav 生成完成');

% ---- 2. 基波 + ADSR 包络 ----
y_adsr = [];
first_note_env = [];
for i=1:num_notes
    f = freq_map(music_notes{i,1});
    dur = music_notes{i,2};
    N = round(dur*fs);
    t = (0:N-1)/fs;
    if f==0
        seg = zeros(1,N);
    else
        carrier = A*sin(2*pi*f*t);
        env = adsr_envelope(N, fs, attackTime, decayTime, sustainLevel, releaseTime);
        seg = carrier .* env;
        if isempty(first_note_env) && ~strcmp(music_notes{i,1}, '0')
            first_note_env = env;
        end
    end
    y_adsr = [y_adsr, seg];
end
audiowrite('4-4.wav', y_adsr, fs);
disp('4-4.wav 生成完成');

% ---- 3. 多谐波 + ADSR 包络 ----
harm_amp = [0.4, 0.25, 0.15];  % 2,3,4次谐波
y_harm = [];
for i=1:num_notes
    f0 = freq_map(music_notes{i,1});
    dur = music_notes{i,2};
    N = round(dur*fs);
    t = (0:N-1)/fs;
    if f0==0
        seg = zeros(1,N);
    else
        sig = A*sin(2*pi*f0*t) + harm_amp(1)*sin(2*pi*2*f0*t) + ...
              harm_amp(2)*sin(2*pi*3*f0*t) + harm_amp(3)*sin(2*pi*4*f0*t);
        env = adsr_envelope(N, fs, attackTime, decayTime, sustainLevel, releaseTime);
        seg = sig .* env;
    end
    y_harm = [y_harm, seg];
end
y_harm = y_harm / max(abs(y_harm));  % 归一化
audiowrite('4-5.wav', y_harm, fs);
disp('4-5.wav 生成完成');

%% ========== 绘图 ==========
%% 图 1：时域波形（三首音乐，显示前5秒）
dur_plot = min(5, length(y_pure)/fs);
N_plot = round(dur_plot*fs);
t_plot = (0:N_plot-1)/fs;

figure('Name', '图1 三首音乐时域波形', 'Position', [100,100,1000,800]);
subplot(3,1,1);
plot(t_plot, y_pure(1:N_plot), 'b');
title('(a) 4-3.wav 纯基波无包络'); ylabel('幅度'); grid;
subplot(3,1,2);
plot(t_plot, y_adsr(1:N_plot), 'r');
title('(b) 4-4.wav 基波+ADSR包络'); ylabel('幅度'); grid;
subplot(3,1,3);
plot(t_plot, y_harm(1:N_plot), 'g');
title('(c) 4-5.wav 多谐波+ADSR+归一化'); xlabel('时间 (s)'); ylabel('幅度'); grid;

%% 图 2：第一个有效音符的 ADSR 包络
if ~isempty(first_note_env)
    figure('Name', '图2 第一个有效音符的ADSR包络');
    t_env = (0:length(first_note_env)-1)/fs;
    plot(t_env, first_note_env, 'r', 'LineWidth', 2);
    xlabel('时间 (s)'); ylabel('幅度'); title('ADSR包络曲线');
    grid; xlim([0, max(t_env)]); ylim([-0.05,1.05]);
end

%% 图 3 & 图 4：幅度谱和相位谱（整个乐曲）
NFFT = 2^nextpow2(length(y_pure));
f = (0:NFFT/2) * fs / NFFT;

% 计算幅度和相位（单边）
Y_pure = fft(y_pure, NFFT);
Y_adsr = fft(y_adsr, NFFT);
Y_harm = fft(y_harm, NFFT);

amp_pure = abs(Y_pure(1:NFFT/2+1));
amp_adsr = abs(Y_adsr(1:NFFT/2+1));
amp_harm = abs(Y_harm(1:NFFT/2+1));

pha_pure = angle(Y_pure(1:NFFT/2+1));
pha_adsr = angle(Y_adsr(1:NFFT/2+1));
pha_harm = angle(Y_harm(1:NFFT/2+1));

% 相位掩码：只显示幅度大于阈值（最大幅度的5%）的频点
thr = 0.05;
pha_pure(amp_pure < thr*max(amp_pure)) = NaN;
pha_adsr(amp_adsr < thr*max(amp_adsr)) = NaN;
pha_harm(amp_harm < thr*max(amp_harm)) = NaN;

%% 图 3：幅度谱（双边显示 0~fs/2）
figure('Name', '图3 三首音乐幅度谱', 'Position', [100,100,1000,800]);
subplot(3,1,1);
plot(f, amp_pure, 'b');
xlabel('频率 (Hz)'); ylabel('幅度'); title('(a) 4-3.wav 幅度谱');
xlim([0, 2000]); grid;
subplot(3,1,2);
plot(f, amp_adsr, 'r');
xlabel('频率 (Hz)'); ylabel('幅度'); title('(b) 4-4.wav 幅度谱');
xlim([0, 2000]); grid;
subplot(3,1,3);
plot(f, amp_harm, 'g');
xlabel('频率 (Hz)'); ylabel('幅度'); title('(c) 4-5.wav 幅度谱');
xlim([0, 2000]); grid;

%% 图 4：相位谱（带掩码）
figure('Name', '图4 三首音乐相位谱', 'Position', [100,100,1000,800]);
subplot(3,1,1);
plot(f, pha_pure, 'b-', 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('相位 (rad)'); title('(a) 4-3.wav 相位谱');
xlim([0, 2000]); ylim([-pi,pi]); grid;
subplot(3,1,2);
plot(f, pha_adsr, 'r-', 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('相位 (rad)'); title('(b) 4-4.wav 相位谱');
xlim([0, 2000]); ylim([-pi,pi]); grid;
subplot(3,1,3);
plot(f, pha_harm, 'g-', 'LineWidth', 1);
xlabel('频率 (Hz)'); ylabel('相位 (rad)'); title('(c) 4-5.wav 相位谱');
xlim([0, 2000]); ylim([-pi,pi]); grid;

disp('所有图形已生成，音频文件保存在当前目录。');