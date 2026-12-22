"""WhenApp'in bildirim sesini üretir (yalnızca Python standart kütüphanesi).

Çalıştırma: python tool/bildirim_sesi_uret.py
Notaları değiştirmek için NOTES listesini düzenle.
"""
import array
import math
import sys
import wave
from pathlib import Path

RATE = 44100
LENGTH = 1.3
OUT = (
    Path(__file__).resolve().parent.parent
    / "android/app/src/main/res/raw/whenapp_bildirim.wav"
)

# (başlangıç sn, frekans Hz, ses gücü): Re5, La5, Fa#6; soru sorar gibi yükselir.
NOTES = [(0.00, 587.33, 0.8), (0.13, 880.00, 0.8), (0.26, 1479.98, 0.9)]
# Marimba benzeri tını: (frekans katı, güç, sönme hızı)
PARTIALS = [(1.0, 1.0, 5.0), (2.0, 0.18, 8.0), (3.93, 0.22, 18.0)]


def sample(t: float) -> float:
    value = 0.0
    for start, freq, gain in NOTES:
        dt = t - start
        if dt < 0:
            continue
        attack = min(1.0, dt / 0.004)
        for ratio, power, decay in PARTIALS:
            value += (
                gain * power * attack * math.exp(-decay * dt)
                * math.sin(2 * math.pi * freq * ratio * dt)
            )
    # Son 150 ms'de sıfıra iner; çıtlama olmaz.
    return value * min(1.0, (LENGTH - t) / 0.15)


raw = [sample(i / RATE) for i in range(int(RATE * LENGTH))]
peak = max(abs(v) for v in raw)
pcm = array.array("h", (int(v / peak * 0.8 * 32767) for v in raw))
if sys.byteorder == "big":
    pcm.byteswap()
with wave.open(str(OUT), "wb") as f:
    f.setnchannels(1)
    f.setsampwidth(2)
    f.setframerate(RATE)
    f.writeframes(pcm.tobytes())
print(f"{OUT.name}: {OUT.stat().st_size // 1024} KB")
