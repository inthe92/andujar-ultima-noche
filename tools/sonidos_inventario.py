"""Ruido de papel y resonancia corta de la medalla, sin muestras externas."""
import math
from pathlib import Path
import random
import struct
import wave

base = Path(__file__).resolve().parents[1] / 'noche' / 'medalla'
rng = random.Random(1227)
for name in ['papel', 'plata']:
    samples = []
    prev = 0.
    for i in range(16800):
        t = i / 32000.
        if name == 'plata':
            value = sum(math.sin(math.tau*f*t) * math.exp(-d*t) * a
                        for f, d, a in [(1211, 13, .31), (2671, 20, .17), (3189, 25, .08)])
        else:
            noise = rng.uniform(-1, 1)
            value = (noise - prev) * sum(a*math.exp(-((t-c)/w)**2)
                                        for a,c,w in [(.11,.06,.04),(.16,.15,.043),(.055,.21,.03)])
            prev = .75 * prev + .25 * noise
        samples.append(int(value * 32000 * min(1.,t*500)))
    with wave.open(str(base / (name+'.wav')), 'wb') as out:
        out.setparams((1,2,32000,0,'NONE','NONE'))
        out.writeframes(struct.pack('<%dh' % len(samples), *samples))
