import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

# 시스템 계수 (b: 분자, a: 분모)
b = [1, 0]
a = [1, -0.9]

# 극점과 영점 계산
zeros, poles, gain = signal.tf2zpk(b, a)



w, h = signal.freqz(b, a)

plt.figure(figsize=(10, 6))

# Magnitude Response
plt.subplot(2, 1, 1)
plt.plot(w, 20 * np.log10(np.abs(h)))
plt.title('Frequency Response')
plt.ylabel('Magnitude [dB]')
plt.grid(True)

# Phase Response
plt.subplot(2, 1, 2)
plt.plot(w, np.angle(h))
plt.ylabel('Phase [radians]')
plt.xlabel('Frequency [rad/sample]')
plt.grid(True)

plt.tight_layout()
plt.show()
