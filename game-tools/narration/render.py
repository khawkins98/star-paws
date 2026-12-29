"""Offline production only. Load Kokoro once per worker, write reusable sentence MP3s."""
import argparse
import concurrent.futures
import json
import os
from pathlib import Path
import time

os.environ["OPENBLAS_NUM_THREADS"] = "1"
import lameenc
import numpy as np
import onnxruntime as rt
from kokoro_onnx import Kokoro


def boot(folder):
    global kokoro, target
    target = folder / "sentences"
    config = rt.SessionOptions()
    config.enable_cpu_mem_arena = False
    config.intra_op_num_threads = config.inter_op_num_threads = 1
    session = rt.InferenceSession(str(folder / "kokoro-v1.0.int8.onnx"), config, providers=["CPUExecutionProvider"])
    kokoro = Kokoro.from_session(session, str(folder / "voices-v1.0.bin"))


def render(entry):
    key, line = entry
    file = target / (key + ".mp3")
    if file.exists():
        return
    x, rate = kokoro.create(line, voice="bm_george", speed=0.98, lang="en-gb")
    assert rate == 24000 and np.isfinite(x).all()
    active = np.flatnonzero(abs(x) > 0.006)
    assert active.size and len(x) / rate > 0.22, line
    x = x[max(0, active[0] - 1920):active[-1] + 2400]
    x = np.pad(x, (720, 2880))
    gain = min(0.90 / np.max(abs(x)), 0.073 / np.sqrt(np.mean(x ** 2)))
    pcm = (x * gain * 32767).astype("<i2").tobytes()
    enc = lameenc.Encoder()
    enc.set_bit_rate(48)
    enc.set_in_sample_rate(rate)
    enc.set_channels(1)
    enc.set_quality(2)
    temp = file.with_suffix(".tmp")
    temp.write_bytes(enc.encode(pcm) + enc.flush())
    temp.replace(file)
    return (key, round(len(x) / rate, 2), line)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("folder", type=Path)
    parser.add_argument("-j", default=8, type=int)
    args = parser.parse_args()
    cache = args.folder / "sentences"
    cache.mkdir(exist_ok=True)
    jobs = json.loads((args.folder / "scripts.json").read_text())
    start = time.monotonic()
    with concurrent.futures.ProcessPoolExecutor(args.j, initializer=boot, initargs=(args.folder,)) as pool:
        for i, result in enumerate(pool.map(render, jobs.items())):
            if result:
                print(i, round(time.monotonic() - start, 1), *result, flush=True)
