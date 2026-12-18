"""Generate the brief fictional electrical sound used by Protección Civil."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 32000
rng = random.Random(147)
path = Path(__file__).resolve().parents[1] / "noche/descarga.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "NONE"))
    samples = bytearray()
    for i in range(round(0.30 * rate)):
        t = i / rate
        phase = 1450 * t - 1700 * t * t
        bursts = (0.32 + 0.68 * abs(math.sin(2 * math.pi * 33 * t)))
        envelope = min(1.0, t * 850) * math.exp(-t * 13.0) * bursts
        signal = 0.45 * math.sin(phase * math.tau) + 0.38 * rng.uniform(-1, 1)
        signal += 0.17 * math.sin(phase * math.tau * 2.26)
        samples.extend(struct.pack("<h", round(27000 * envelope * signal)))
    stream.writeframes(samples)
