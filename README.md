# \# Signal Detection \& Synchronization System using Hybrid Pulse Compression

# 

# \## 📌 Tổng quan dự án (Overview)

# Dự án mô phỏng hệ thống phát hiện và đồng bộ tín hiệu trong môi trường nhiễu cực đại (Low SNR), ứng dụng kỹ thuật \*\*Hybrid Pulse Compression\*\* (Barker 13 + LFM) và bộ dò ngưỡng thích nghi \*\*CA-CFAR\*\*.

# 

# Dự án được thiết kế dưới dạng ứng dụng giao diện (GUI) trên MATLAB App Designer, hỗ trợ đánh giá hiệu năng thời gian thực và phân tích thống kê Monte Carlo.

# 

# \## 🚀 Tính năng cốt lõi (Key Features)

# \* \*\*Waveform Design:\*\* Thiết kế xung lai (Hybrid) kết hợp mã Barker 13 và LFM Chirp để tối ưu hóa hàm tự tương quan, giảm búp sóng phụ (Sidelobes).

# \* \*\*Optimal Filtering:\*\* Triển khai bộ lọc \*\*Matched Filter\*\* trên miền tần số (Fast Convolution) để cực đại hóa SNR đầu ra.

# \* \*\*Adaptive Detection:\*\* Thuật toán \*\*CA-CFAR\*\* (Cell-Averaging Constant False Alarm Rate) tự động điều chỉnh ngưỡng dựa trên nhiễu nền thực tế.

# \* \*\*Signal Refinement:\*\* Tích hợp \*\*Non-Maximum Suppression (NMS)\*\* để gom cụm và xác định duy nhất một tọa độ mục tiêu chính xác.

# \* \*\*Performance Analysis:\*\* Mô phỏng \*\*Monte Carlo\*\* để vẽ đường cong xác suất phát hiện $P\_d$ vs $SNR$.

# 

# \## 🛠 Thông số kỹ thuật (Technical Specs)

# | Tham số | Giá trị |

# | :--- | :--- |

# | Sampling Frequency ($f\_s$) | 1 MHz |

# | Signal Bandwidth ($B$) | 100 kHz |

# | Waveform | Barker 13-coded LFM |

# | Detection Algorithm | CA-CFAR |

# | Target Delay | Variable (Default 3000 samples) |

# 

# \## 📊 Kết quả đạt được (Results)

# Hệ thống có khả năng phát hiện chính xác mục tiêu ở mức \*\*SNR = -15 dB\*\* với xác suất báo động giả ($P\_{fa}$) thấp.

# 

# !\[UI Screenshot](results/UI\_Screenshot.png)

# \*Hình 1: Giao diện mô phỏng với Peak phát hiện sắc nét sau khi qua NMS.\*

# 

# \## 📖 Hướng dẫn sử dụng (How to Run)

# 1\. Yêu cầu: MATLAB R2021a trở lên.

# 2\. Mở file `src/Hethong.mlapp`.

# 3\. Nhấn \*\*Run\*\* để bắt đầu giao diện.

# 4\. Điều chỉnh thanh trượt \*\*SNR\*\* và quan sát kết quả tại Tab \*\*Real-time Monitor\*\*.

# 5\. Chuyển sang Tab \*\*Monte Carlo Analysis\*\* để đánh giá hiệu năng thống kê.

