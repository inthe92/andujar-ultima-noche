"""Original electric olive-harvester motor and reciprocating comb loop."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 32000
SECONDS = 2
count = RATE * SECONDS
rng = random.Random(746)
noise = [rng.uniform(-1.0, 1.0) for _ in range(count)]
samples = bytearray()

for i in range(count):
    t = i / RATE
    phase = math.tau * 286 * t + 0.19 * math.sin(math.tau * 3 * t)
    # Electric whine over the back-and-forth clatter of both combs.
    motor = (
        0.26 * math.sin(phase)
        + 0.18 * math.sin(phase * 2.0 + 0.4)
        + 0.10 * math.sin(phase * 3.0 - 0.5)
        + 0.055 * math.sin(phase * 5.0 + 0.9)
    )
    oscillation = math.sin(math.tau * 12 * t)
    rattle = abs(oscillation) ** 9
    grid = (
        0.22 * math.sin(math.tau * 96 * t)
        + 0.12 * math.sin(math.tau * 144 * t + 0.4)
        + 0.10 * math.sin(math.tau * 312 * t)
    ) * (0.28 + rattle)
    rasp = noise[i] - 0.48 * noise[(i - 1) % count]
    signal = motor * (0.82 + 0.18 * abs(oscillation)) + grid
    signal += rasp * (0.055 + 0.20 * rattle)
    samples.extend(struct.pack("<h", round(28500 * math.tanh(signal))))

output = Path(__file__).resolve().parents[1] / "noche" / "vareador.wav"
with wave.open(str(output), "wb") as stream:
    stream.setparams((1, 2, RATE, 0, "NONE", "NONE"))
    stream.writeframes(samples)
