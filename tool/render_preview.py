"""Offline development fixtures only. Never write to assets/voice."""
from pathlib import Path
import hashlib
import json
import re
import sys

import lameenc
import numpy as np
from piper_tts import PiperVoice

out = Path('assets/preview')
catalog = json.load(sys.stdin)
voices = [PiperVoice.load(name) for name in sys.argv[1:]]
if not voices:
    raise SystemExit('Pass one or more local Piper .onnx files')
index = {}


def write_sample(voice, text, dest):
    rate = voice.config.sample_rate
    speech = [chunk.audio_int16_array for chunk in voice.synthesize(text)]
    gap = np.zeros(rate // 6, dtype=np.int16)
    audio = np.concatenate([part for chunk in speech for part in (chunk, gap)])
    above = np.flatnonzero(np.abs(audio.astype(float)) > 100)
    if len(above) < 50:
        raise ValueError(text)
    start = max(0, above[0] - rate // 20)
    end = above[-1] + rate // 8
    encoder = lameenc.Encoder()
    encoder.set_channels(1)
    encoder.set_in_sample_rate(rate)
    encoder.set_bit_rate(48)
    encoder.set_quality(3)
    payload = encoder.encode(audio[start:end].tobytes()) + encoder.flush()
    dest.write_bytes(payload)


for line in catalog['lines']:
    sample = line.replace('’', "'").replace('‘', "'").strip('“”')
    speaker = 0
    if line in catalog['world']:
        speaker = catalog['world'].index(line) % len(voices)
    if ' ' not in sample:
        sample = sample.strip(',.?!:;“”"').lower()
        sample = {'i':'I', 'a':'A', 'i’m':"I'm", 'ok':'okay', 'it':'it'}.get(sample,sample)
    if not re.search('[a-zA-Z0-9]', sample):
        raise ValueError(line)
    name = hashlib.sha256(f'{speaker}|{sample}'.encode()).hexdigest()[:20]+'.mp3'
    if not (out/name).exists():
        write_sample(voices[speaker], sample, out/name)
    index[line] = name
    if len(index)%100 == 0:
        print(len(index), '/', len(catalog['lines']), flush=True)
(out/'index.json').write_text(json.dumps(index, ensure_ascii=False, indent=1)+'\n')
print(len(index),'keys,',len(set(index.values())),'files')
