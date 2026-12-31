"""Common mono PCM I/O for the private Machinist listening exports."""
from array import array
import base64
import io
import sys
import wave

RATE = 48000
MS = RATE // 1000


def read(source, duration=None):
    with wave.open(io.BytesIO(base64.b64decode(source))) as src:
        if src.getparams()[:3] != (1, 2, RATE):
            raise ValueError("Expected 48 kHz mono 16-bit WAV")
        if duration is not None and src.getnframes() != duration * MS:
            raise ValueError(f"Expected {duration} ms of audio")
        samples = array("h", src.readframes(src.getnframes()))
        if len(samples) != src.getnframes():
            raise ValueError("Truncated recording")
    if sys.byteorder == "big":
        samples.byteswap()
    return samples


def write(out, name, samples):
    pcm = array("h", samples)
    if sys.byteorder == "big":
        pcm.byteswap()
    with wave.open(str(out / f"{name}.wav"), "wb") as dest:
        dest.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        dest.writeframes(pcm.tobytes())
