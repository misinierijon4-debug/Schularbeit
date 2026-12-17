import array, json, pathlib, wave

levels = []
for path in sorted(pathlib.Path("public/robot").glob("S1-0[567].wav")):
    with wave.open(str(path)) as wav:
        rate = wav.getframerate()
        assert wav.getnchannels() == 1 and wav.getsampwidth() == 2
        data = array.array("h", wav.readframes(wav.getnframes()))
    print(path, len(data)/rate)
    # Dauer jedes Visems laut lokalem Sprachsynthesizer. Bei einem neuen
    # Take ohne passende Daten nur den Sprachpegel verwenden.
    cues = []
    timing = path.with_suffix(".txt")
    if timing.exists() and timing.stat().st_mtime >= path.stat().st_mtime:
        end = 0
        for line in timing.read_text().splitlines():
            _, duration, viseme = map(int, line.split())
            end += duration
            cues.append((end, viseme))
    frames = []
    for i in range(round(len(data) * 24 / rate)):
        samples = data[i*rate//24:(i+1)*rate//24]
        level = sum(abs(x) for x in samples) / len(samples)
        # Lippen führen dem Laut leicht voraus.
        code = next((v for t, v in cues if t > (i+1)*1000/24), -1)
        frames.append([round(100*min(1, (level/4700)**0.7)), code])
    levels.append(frames)
pathlib.Path("src/pegel.ts").write_text(
    "// Generiert mit robot.py. Je Bild [Pegel in Prozent, Visem].\n"
    "export const pegel: [number, number][][] = " + json.dumps(levels) + ";\n")

# Synthetische Geräusche für die stumme erste Hälfte der Schnittprobe.
from math import exp, sin, tau
from random import Random

rng = Random(1)
rate = 24000
track = array.array("h", [0]) * (11 * rate)

def sound(start, length, sample):
    for i in range(round(length * rate)):
        track[round(start * rate) + i] += round(sample(i / rate))

for start, hz in [(0.1, 660), (0.21, 990)]:
    sound(start, .65, lambda t: 4100 * sin(tau * hz * t) * exp(-10*t))
# Die beiden Bildstörungen folgen der neuen Augenaufnahme.
for start in [3+27/24, 3+34/24]:
    sound(start, .08, lambda t: rng.uniform(-1200, 1200) * exp(-16*t))
sound(4, 236/24-4, lambda t: 420 * min(1,t) * sin(tau * 116 * t))
sound(236/24, .32, lambda t: 9200 * sin(tau * (104-100*t) * t) * exp(-20*t))
with wave.open("public/robot/labor.wav", "wb") as wav:
    wav.setparams((1, 2, rate, 0, "NONE", "NONE"))
    wav.writeframes(track.tobytes())
