"""Synthesize a seamless fictional two-stroke brushcutter engine loop."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 32000
SECONDS = 2
count = RATE * SECONDS
rng = random.Random(415)
noise = [rng.uniform(-1.0, 1.0) for _ in range(count)]
samples = bytearray()

for index in range(count):
    t = index / RATE
    phase = math.tau * 124 * t + 0.28 * math.sin(math.tau * 2 * t)
    phase += 0.12 * math.sin(math.tau * 7 * t)
    pulse = max(0.0, math.sin(phase + 0.5)) ** 1.7
    # Uneven combustion, metallic harmonics and a broadband exhaust hiss.
    engine = sum(
        weight * math.sin(phase * harmonic + offset)
        for harmonic, weight, offset in (
            (1, 0.46, 0.0), (2, 0.27, 0.6), (3, 0.23, -0.5),
            (4, 0.15, 0.8), (6, 0.12, -0.9), (8, 0.08, 0.3),
            (11, 0.06, 0.4), (15, 0.045, -0.7),
        )
    )
    rasp = noise[index] - 0.56 * noise[(index - 1) % count]
    signal = engine * (0.91 + 0.09 * math.sin(math.tau * 5 * t))
    signal += rasp * (0.10 + 0.24 * pulse)
    samples.extend(struct.pack("<h", round(27800 * math.tanh(signal))))

output = Path(__file__).resolve().parents[1] / "noche" / "desbrozadora.wav"
with wave.open(str(output), "wb") as stream:
    stream.setparams((1, 2, RATE, 0, "NONE", "NONE"))
    stream.writeframes(samples)
