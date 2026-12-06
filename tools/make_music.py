"""Desk Stories — placeholder background music (a calm lo-fi loop).

Replace assets/audio/music_loop.wav once a real track is available.
Usage:  python tools/make_music.py
"""
import os
import wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "audio", "music_loop.wav")
RATE = 22050
BPM = 72
BEAT = 60.0 / BPM
BARS = 8
LENGTH = BARS * 4 * BEAT
rng = np.random.default_rng(7)


def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def epiano(freq, dur, vel=1.0):
    t = np.arange(int(dur * RATE)) / RATE
    env = np.minimum(1.0, t / 0.012) * np.exp(-t * 1.6)
    trem = 1.0 + 0.12 * np.sin(2 * np.pi * 4.2 * t)
    tone = np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(2 * np.pi * freq * 2 * t) * np.exp(-t * 4) \
        + 0.12 * np.sin(2 * np.pi * freq * 3 * t) * np.exp(-t * 7)
    return tone * env * trem * vel


def bell(freq, dur, vel=1.0):
    t = np.arange(int(dur * RATE)) / RATE
    env = np.minimum(1.0, t / 0.004) * np.exp(-t * 3.2)
    return (np.sin(2 * np.pi * freq * t) + 0.3 * np.sin(2 * np.pi * freq * 4.01 * t) * np.exp(-t * 9)) * env * vel


def bass(freq, dur, vel=1.0):
    t = np.arange(int(dur * RATE)) / RATE
    env = np.minimum(1.0, t / 0.02) * np.exp(-t * 1.2)
    return (np.sin(2 * np.pi * freq * t) + 0.2 * np.sin(2 * np.pi * freq * 2 * t)) * env * vel


def add(buf, sig, at):
    i = int(at * RATE)
    n = len(sig)
    end = i + n
    if end <= len(buf):
        buf[i:end] += sig
    else:  # wrap around to the start (seamless loop)
        k = len(buf) - i
        buf[i:] += sig[:k]
        buf[:n - k] += sig[k:]


def main():
    n = int(LENGTH * RATE)
    buf = np.zeros(n)
    # Fmaj7 - Em7 - Dm7 - Cmaj7 (two bars each)
    chords = [[53, 57, 60, 64], [52, 55, 59, 62], [50, 53, 57, 60], [48, 52, 55, 59]]
    roots = [41, 40, 38, 36]
    for bar in range(BARS):
        ci = bar // 2
        t0 = bar * 4 * BEAT
        for hit, vel in ((0.0, 0.55), (2.5, 0.38)):
            for k, note in enumerate(chords[ci]):
                add(buf, epiano(midi(note), 3.0, vel * 0.32), t0 + hit * BEAT + k * 0.018 + rng.uniform(0, 0.01))
        add(buf, bass(midi(roots[ci]), 2.2, 0.5), t0)
        add(buf, bass(midi(roots[ci] + 7), 1.5, 0.35), t0 + 2 * BEAT)
        # soft hi-hat
        for b in range(8):
            if b % 2 == 1:
                tick = rng.uniform(-1, 1, int(0.03 * RATE)) * np.exp(-np.arange(int(0.03 * RATE)) / RATE * 160)
                add(buf, tick * 0.05, t0 + b * BEAT / 2)
    # music box melody (pentatonic)
    scale = [72, 74, 76, 79, 81, 84]
    for bar in range(BARS):
        t0 = bar * 4 * BEAT
        for step in range(8):
            if rng.random() < 0.38:
                add(buf, bell(midi(scale[rng.integers(len(scale))]), 1.4, 0.14), t0 + step * BEAT / 2)
    # vinyl crackle
    crackle = np.zeros(n)
    idx = rng.integers(0, n, 260)
    crackle[idx] = rng.uniform(-0.25, 0.25, len(idx))
    hiss = rng.normal(0, 0.006, n)
    buf += crackle + hiss
    # one-pole low-pass filter for a warm tone (wraps around the loop)
    a = 0.22
    y = 0.0
    for _ in range(2):
        out = np.empty(n)
        for i in range(n):
            y += (buf[i] - y) * a
            out[i] = y
    buf = out
    buf /= np.max(np.abs(buf)) + 1e-9
    buf *= 0.55
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with wave.open(OUT, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes((buf * 32000).astype(np.int16).tobytes())
    print("music:", OUT, round(LENGTH, 1), "s")


if __name__ == "__main__":
    main()
