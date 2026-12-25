"""Makes KidsPiano/Resources/Piano/piano-<midi>.wav from Salamander Grand Piano recordings.

Usage: python3 make_piano_sounds.py <folder with C4.mp3, Ds4.mp3 ...> <output folder>
Recordings: https://github.com/Tonejs/audio/tree/master/salamander (CC BY 3.0, Alexander Holm)
"""
import subprocess
import sys

SOURCES = {60: "C4", 63: "Ds4", 66: "Fs4", 69: "A4", 72: "C5", 75: "Ds5", 78: "Fs5"}
# Evens out the loudness of the recordings, in dB.
GAINS = {60: 4, 63: 6, 66: 6, 69: 8, 72: 13, 75: 10, 78: 8}
SECONDS = 2.8

source, output = sys.argv[1:3]
for midi in range(60, 80):
    nearest = min(SOURCES, key=lambda recorded: abs(recorded - midi))
    rate = round(44100 * 2 ** ((midi - nearest) / 12))
    filters = (
        "pan=mono|c0=0.5*c0+0.5*c1,silenceremove=start_periods=1:start_threshold=-50dB,"
        f"asetrate={rate},aresample=44100,volume={GAINS[nearest]}dB,alimiter=limit=0.9:level=false,"
        f"atrim=duration={SECONDS},afade=t=out:st={SECONDS - 1}:d=1"
    )
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{source}/{SOURCES[nearest]}.mp3",
                    "-af", filters, "-c:a", "pcm_s16le", "-bitexact", f"{output}/piano-{midi}.wav"], check=True)
