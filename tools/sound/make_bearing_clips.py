"""Makes the listening clips: one short sound, heard from each direction on headphones.

The head responses are the 48 kHz, 24-bit, diffuse-field compensated ones of SADIE Subject_002, as shipped with Resonance
Audio (Apache 2.0): https://github.com/resonance-audio/resonance-audio, third_party/SADIE_hrtf_database.

    python3 -I tools/sound/make_bearing_clips.py <.../WAV/Subject_002/DFC/48K_24bit> game/atmos/sound
"""
import sys, wave
from pathlib import Path
import numpy as np

RATE = 48000
# name: (azimuth counted to the left, elevation), as in the names of the SADIE files
WAYS = {
    "front": (0, 0), "left": (90, 0), "right": (270, 0), "back": (180, 0), "above": (0, 90),
    "top_front_left": (45, 45), "top_front_right": (315, 45), "top_back_left": (135, 45), "top_back_right": (225, 45),
}


def read(path):
    with wave.open(str(path)) as f:
        assert (f.getframerate(), f.getnchannels(), f.getsampwidth()) == (RATE, 2, 3), path
        raw = np.frombuffer(f.readframes(f.getnframes()), np.uint8).reshape(-1, 2, 3).astype(np.int32)
    value = raw[..., 0] | raw[..., 1] << 8 | raw[..., 2] << 16
    return np.where(value >= 1 << 23, value - (1 << 24), value) / float(1 << 23)


def source():
    """Three bursts of pink noise. Broad noise has the high end that tells front from back and up from down."""
    rng = np.random.default_rng(7)
    n = int(RATE * 0.16)
    out = np.zeros(int(RATE * 1.1))
    for i in range(3):
        spectrum = np.fft.rfft(rng.standard_normal(n))
        f = np.fft.rfftfreq(n, 1 / RATE)
        spectrum *= np.where((f > 120) & (f < 17000), 1 / np.sqrt(np.maximum(f, 1)), 0)
        burst = np.fft.irfft(spectrum, n)
        edge = int(RATE * 0.005)
        ramp = np.sin(np.linspace(0, np.pi / 2, edge)) ** 2
        burst[:edge] *= ramp
        burst[-edge:] *= ramp[::-1]
        at = int(RATE * (0.05 + i * 0.36))
        out[at:at + n] += burst / np.sqrt(np.mean(burst ** 2))
    return out


def main(responses, out):
    dry = source()
    made = {}
    for name, (azimuth, elevation) in WAYS.items():
        ears = read(Path(responses) / f"azi_{azimuth}_ele_{elevation}_DFC.wav")
        wet = np.stack([np.convolve(dry, ears[:, e]) for e in (0, 1)], axis=1)
        # The same energy over both ears for every direction, so that loudness gives nothing away.
        made[name] = wet / np.sqrt(np.mean(wet ** 2))
    gain = 10 ** (-3 / 20) / max(np.abs(w).max() for w in made.values())
    dither = np.random.default_rng(1)
    for name, wet in made.items():
        steps = np.round(wet * gain * 32767 + dither.uniform(-0.5, 0.5, wet.shape) + dither.uniform(-0.5, 0.5, wet.shape))
        with wave.open(str(Path(out) / f"{name}.wav"), "wb") as f:
            f.setnchannels(2)
            f.setsampwidth(2)
            f.setframerate(RATE)
            f.writeframes(steps.astype("<i2").tobytes())
        level = 20 * np.log10(np.sqrt(np.mean(wet ** 2, axis=0)))
        print(f"{name:16} left minus right: {level[0] - level[1]:+5.1f} dB")


if __name__ == "__main__":
    main(*sys.argv[1:3])
