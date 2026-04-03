% =========================================================================
% PROJECT: Hybrid Pulse Compression (Barker 13 + LFM)
% =========================================================================
clear; clc; close all;

%% 1. SYSTEM PARAMETERS
fs = 1e6;                 % Sampling frequency: 1 MHz
T_chip = 1e-4;            % Duration of one LFM chip: 100 us
B = 100e3;                % Bandwidth of LFM: 100 kHz
K = B / T_chip;           % LFM Sweep rate
barker13 = [1 1 1 1 1 -1 -1 1 1 -1 1 -1 1]; % Barker Code 13
N_chip = length(barker13);

%% 2. GENERATE SIGNATURE SIGNAL (HYBRID BARKER-LFM)
t_chip = 0:1/fs:T_chip-(1/fs);          % Time vector for 1 chip
% Base LFM (Chirp) signal from -B/2 to B/2
lfm_base = exp(1j * pi * K * (t_chip - T_chip/2).^2); 

% Hybrid Signal Generation using Kronecker product equivalent
tx_sig = [];
for i = 1:N_chip
    tx_sig = [tx_sig, barker13(i) * lfm_base]; 
end
N_tx = length(tx_sig);

%% 3. SIMULATE CHANNEL (DELAY & NOISE)
delay_samples = 3000;                   % Simulate a target/signal delay
rx_clean = [zeros(1, delay_samples), tx_sig, zeros(1, 2000)]; % Zero padding
N_rx = length(rx_clean);

SNR_dB = -15;                           % Very noisy environment (-15 dB)
% Add Additive White Gaussian Noise (AWGN)
noise_power = 10^(-SNR_dB/10) * var(rx_clean);
noise = sqrt(noise_power/2) * (randn(1, N_rx) + 1j*randn(1, N_rx));
rx_noisy = rx_clean + noise;

%% 4. MATCHED FILTER (USING FFT - FAST CONVOLUTION)
% Zero-pad reference signal to match Rx length for FFT
tx_ref_padded = [tx_sig, zeros(1, N_rx - N_tx)];

% Matched Filter equation in Frequency Domain: Y(f) = Rx(f) * conj(Tx(f))
Rx_F = fft(rx_noisy);
Tx_F = fft(tx_ref_padded);
Y_F = Rx_F .* conj(Tx_F);
mf_out = ifft(Y_F);                     % Transform back to time domain

% Calculate Normalized Magnitude in dB
mf_mag = abs(mf_out);
mf_mag_dB = 20*log10(mf_mag / max(mf_mag));

%% 5. PLOTTING RESULTS
figure('Name', 'Hybrid Pulse Compression System', 'Position', [100 100 900 600]);

% Plot 1: Transmitted Hybrid Signal (Real part)
subplot(3,1,1);
plot(real(tx_sig));
title('Transmitted Signature: Barker 13 + LFM (Real Part)');
xlabel('Samples'); ylabel('Amplitude'); grid on;
xlim([0 N_tx]);

% Plot 2: Received Signal with AWGN (-15 dB SNR)
subplot(3,1,2);
plot(real(rx_noisy));
title(sprintf('Received Signal in AWGN (SNR = %d dB) - Signal is hidden', SNR_dB));
xlabel('Samples'); ylabel('Amplitude'); grid on;

% Plot 3: Matched Filter Output (Detection)
subplot(3,1,3);
plot(mf_mag_dB);
title('Matched Filter Output (Detection Peak)');
xlabel('Samples (Time Delay)'); ylabel('Normalized Magnitude (dB)'); grid on;
yline(-13, 'r--', 'Sidelobe Target Limit'); % Show typical LFM sidelobe level
ylim([-50 5]);

%% 6. CA-CFAR TARGET DETECTION (NÂNG CẤP)
% Đầu vào: mf_mag (Mảng biên độ tuyến tính từ Matched Filter)

% --- Tham số CFAR ---
Pfa = 1e-3;             % Xác suất báo động giả mong muốn (Probability of False Alarm)
N_guard = 4;            % Số cell bảo vệ (mỗi bên) - Tránh năng lượng mục tiêu rò rỉ
N_train = 20;           % Số cell huấn luyện (mỗi bên) - Dùng để ước lượng nhiễu
N_total = N_guard + N_train; 

% Tính hệ số nhân alpha dựa trên Pfa và số cell huấn luyện
alpha = (N_train * 2) * (Pfa^(-1 / (N_train * 2)) - 1);

% Khởi tạo mảng lưu trữ
L = length(mf_mag);
threshold_cfar = zeros(1, L);
detections = zeros(1, L);

% --- Vòng lặp trượt CA-CFAR ---
for i = (N_total + 1) : (L - N_total)
    % 1. Trích xuất vùng huấn luyện (Bỏ qua cell bảo vệ ở giữa)
    leading_cells = mf_mag(i - N_total : i - N_guard - 1);
    lagging_cells = mf_mag(i + N_guard + 1 : i + N_total);
    
    % 2. Ước lượng công suất nhiễu nền (Trung bình cộng)
    noise_level = sum(leading_cells) + sum(lagging_cells);
    noise_level = noise_level / (2 * N_train);
    
    % 3. Tính ngưỡng động
    threshold_cfar(i) = alpha * noise_level;
    
    % 4. Quyết định: Vượt ngưỡng -> Có tín hiệu
    if mf_mag(i) > threshold_cfar(i)
        detections(i) = mf_mag(i); % Lưu lại giá trị đỉnh
    end
end

%% 7. PLOT KẾT QUẢ CFAR
figure('Name', 'CA-CFAR Detection Result', 'Position', [150 150 900 400]);
% Chuyển sang dB để dễ quan sát
plot(20*log10(mf_mag / max(mf_mag)), 'LineWidth', 1.2); hold on;
% Lọc bỏ các giá trị 0 của threshold trước khi plot dB để tránh lỗi log(0)
valid_idx = (N_total + 1) : (L - N_total);
plot(valid_idx, 20*log10(threshold_cfar(valid_idx) / max(mf_mag)), 'r', 'LineWidth', 1.5);

% Đánh dấu điểm phát hiện
detect_idx = find(detections > 0);
plot(detect_idx, 20*log10(detections(detect_idx) / max(mf_mag)), 'g^', 'MarkerFaceColor', 'g', 'MarkerSize', 8);

title(sprintf('CA-CFAR Detection (P_{fa} = %g)', Pfa));
xlabel('Samples'); ylabel('Magnitude (dB)');
legend('Matched Filter Output', 'Dynamic CFAR Threshold', 'Detected Target');
grid on; ylim([-50 5]);