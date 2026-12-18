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

# Plastic housing fracture followed by a short mechanical rattle.
broken = bytearray()
last_noise = 0.0
for index in range(round(0.30 * RATE)):
    t = index / RATE
    white = rng.uniform(-1.0, 1.0)
    crack = (white - 0.72 * last_noise) * math.exp(-t * 105)
    last_noise = white
    click_time = max(0.0, t - 0.038)
    clack = 0.0 if t < 0.038 else (
        0.34 * math.sin(math.tau * 890 * click_time) * math.exp(-click_time * 68)
    )
    rattle = (
        0.26 * math.sin(math.tau * (210 * t - 190 * t * t))
        + 0.18 * math.sin(math.tau * 1560 * t)
    ) * math.exp(-t * 23)
    broken.extend(struct.pack("<h", round(27500 * math.tanh(crack + clack + rattle))))

with wave.open(str(output.with_name("cabezal_roto.wav")), "wb") as stream:
    stream.setparams((1, 2, RATE, 0, "NONE", "NONE"))
    stream.writeframes(broken)
