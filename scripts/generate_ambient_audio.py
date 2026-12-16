import math
import random
import struct
import wave
from pathlib import Path

SAMPLE_RATE = 44100
DURATION_SEC = 18
OVERLAP_SEC = 2.0


def clamp_int16(val: float) -> int:
    v = int(max(-32767.0, min(32767.0, val * 32767.0)))
    return v


def make_seamless_stereo(left_raw, right_raw):
    total_samples = SAMPLE_RATE * DURATION_SEC
    overlap = int(SAMPLE_RATE * OVERLAP_SEC)
    out_l = left_raw[:total_samples]
    out_r = right_raw[:total_samples]
    tail_l = left_raw[total_samples : total_samples + overlap]
    tail_r = right_raw[total_samples : total_samples + overlap]
    for i in range(min(overlap, len(tail_l))):
        alpha = i / float(overlap)
        w_in = math.sin(alpha * math.pi * 0.5)
        w_out = math.cos(alpha * math.pi * 0.5)
        out_l[i] = out_l[i] * w_in + tail_l[i] * w_out
        out_r[i] = out_r[i] * w_in + tail_r[i] * w_out
    return out_l, out_r


def write_wav(path: Path, left, right):
    path.parent.mkdir(parents=True, exist_ok=True)
    frames = bytearray()
    for l_val, r_val in zip(left, right):
        frames.extend(struct.pack("<hh", clamp_int16(l_val), clamp_int16(r_val)))
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(bytes(frames))


def generate_rain(n_samples: int):
    rng = random.Random(101)
    l_buf, r_buf = [], []
    lp_l = lp_r = hp_l = hp_r = 0.0
    prev_l = prev_r = 0.0
    for i in range(n_samples):
        wl = rng.uniform(-1.0, 1.0)
        wr = rng.uniform(-1.0, 1.0)
        # Soft pink-ish rain bed
        lp_l = 0.94 * lp_l + 0.06 * wl
        lp_r = 0.94 * lp_r + 0.06 * wr
        # Gentle high sparkle drops
        hp_l = 0.72 * (hp_l + wl - prev_l)
        hp_r = 0.72 * (hp_r + wr - prev_r)
        prev_l, prev_r = wl, wr
        mod = 0.85 + 0.15 * math.sin(2.0 * math.pi * (i / SAMPLE_RATE) * 0.11)
        l_buf.append((lp_l * 0.55 + hp_l * 0.07) * mod)
        r_buf.append((lp_r * 0.55 + hp_r * 0.07) * mod)
    return l_buf, r_buf


def generate_ocean(n_samples: int):
    rng = random.Random(202)
    l_buf, r_buf = [], []
    brown_l = brown_r = 0.0
    for i in range(n_samples):
        t = i / float(SAMPLE_RATE)
        # Slow natural wave swell (cycle every 6 seconds -> 3 full cycles in 18s)
        swell = 0.35 + 0.65 * (0.5 - 0.5 * math.cos(2.0 * math.pi * t / 6.0)) ** 1.6
        brown_l = 0.985 * brown_l + 0.015 * rng.uniform(-1.0, 1.0)
        brown_r = 0.985 * brown_r + 0.015 * rng.uniform(-1.0, 1.0)
        foam_l = rng.uniform(-0.18, 0.18) * (swell ** 2)
        foam_r = rng.uniform(-0.18, 0.18) * (swell ** 2)
        l_buf.append((brown_l * 2.2 * swell + foam_l * 0.25) * 0.7)
        r_buf.append((brown_r * 2.2 * swell + foam_r * 0.25) * 0.7)
    return l_buf, r_buf


def generate_night_breeze(n_samples: int):
    rng = random.Random(303)
    l_buf, r_buf = [], []
    b1 = b2 = 0.0
    for i in range(n_samples):
        t = i / float(SAMPLE_RATE)
        b1 = 0.978 * b1 + 0.022 * rng.uniform(-1.0, 1.0)
        b2 = 0.978 * b2 + 0.022 * rng.uniform(-1.0, 1.0)
        pan = 0.5 + 0.35 * math.sin(2.0 * math.pi * t / 9.0)
        gust = 0.5 + 0.5 * math.sin(2.0 * math.pi * t / 4.5)
        pad = 0.04 * math.sin(2.0 * math.pi * 174.61 * t) + 0.025 * math.sin(2.0 * math.pi * 261.63 * t)
        l_buf.append((b1 * 1.4 * (0.6 + 0.4 * gust) * pan + pad) * 0.75)
        r_buf.append((b2 * 1.4 * (0.6 + 0.4 * gust) * (1.2 - pan) + pad) * 0.75)
    return l_buf, r_buf


def generate_fireplace(n_samples: int):
    rng = random.Random(404)
    l_buf, r_buf = [], []
    rumble_l = rumble_r = 0.0
    crackle_l = crackle_r = 0.0
    for i in range(n_samples):
        rumble_l = 0.992 * rumble_l + 0.008 * rng.uniform(-1.0, 1.0)
        rumble_r = 0.992 * rumble_r + 0.008 * rng.uniform(-1.0, 1.0)
        if rng.random() < 0.0014:
            crackle_l = rng.uniform(0.25, 0.55)
        if rng.random() < 0.0014:
            crackle_r = rng.uniform(0.25, 0.55)
        crackle_l *= 0.92
        crackle_r *= 0.92
        l_buf.append(rumble_l * 2.4 + crackle_l * rng.uniform(-1.0, 1.0) * 0.35)
        r_buf.append(rumble_r * 2.4 + crackle_r * rng.uniform(-1.0, 1.0) * 0.35)
    return l_buf, r_buf


def generate_warm_focus(n_samples: int):
    # Soft warm harmonic drone (C3 + G3 + D4 gentle ambient chord, harmonic phase-locked at 18s)
    l_buf, r_buf = [], []
    freqs = [(130.81, 0.14), (196.00, 0.10), (293.66, 0.06), (392.00, 0.03)]
    for i in range(n_samples):
        t = i / float(SAMPLE_RATE)
        shimmer = 0.8 + 0.2 * math.sin(2.0 * math.pi * t / 6.0)
        sl = sr = 0.0
        for idx, (f, amp) in enumerate(freqs):
            detune = 0.25 if idx % 2 == 0 else -0.25
            sl += amp * math.sin(2.0 * math.pi * f * t)
            sr += amp * math.sin(2.0 * math.pi * (f + detune) * t)
        l_buf.append(sl * shimmer * 0.85)
        r_buf.append(sr * shimmer * 0.85)
    return l_buf, r_buf


def generate_forest_dawn(n_samples: int):
    rng = random.Random(606)
    l_buf, r_buf = [], []
    b_l = b_r = 0.0
    for i in range(n_samples):
        t = i / float(SAMPLE_RATE)
        b_l = 0.965 * b_l + 0.035 * rng.uniform(-1.0, 1.0)
        b_r = 0.965 * b_r + 0.035 * rng.uniform(-1.0, 1.0)
        chord = 0.055 * math.sin(2.0 * math.pi * 220.0 * t) + 0.035 * math.sin(2.0 * math.pi * 329.63 * t)
        breath = 0.65 + 0.35 * math.sin(2.0 * math.pi * t / 9.0)
        l_buf.append((b_l * 0.9 + chord) * breath)
        r_buf.append((b_r * 0.9 + chord) * breath)
    return l_buf, r_buf


def main():
    root = Path(__file__).resolve().parent.parent
    out_dir = root / "Sources" / "MadarApp" / "Resources" / "Sounds"
    out_dir.mkdir(parents=True, exist_ok=True)
    n_samples = SAMPLE_RATE * (DURATION_SEC + int(OVERLAP_SEC) + 1)

    generators = {
        "rain": generate_rain,
        "ocean": generate_ocean,
        "night_breeze": generate_night_breeze,
        "fireplace": generate_fireplace,
        "warm_focus": generate_warm_focus,
        "forest_dawn": generate_forest_dawn,
    }

    for name, fn in generators.items():
        l_raw, r_raw = fn(n_samples)
        l_loop, r_loop = make_seamless_stereo(l_raw, r_raw)
        wav_path = out_dir / f"{name}.wav"
        write_wav(wav_path, l_loop, r_loop)
        print(f"Generated {wav_path.name} ({wav_path.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
