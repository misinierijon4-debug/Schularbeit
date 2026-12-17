#!/usr/bin/env python3
"""Global FFmpeg/render_full frame range for inclusive numbered shots."""
from pathlib import Path
import json,sys
cue=json.loads((Path(__file__).resolve().parents[1]/'src/s4-cues.json').read_text())
a,b=map(int,sys.argv[1:]);assert 1<=a<=b<=len(cue['starts'])
print(f"{cue['starts'][a-1]}:{cue['starts'][b-1]+cue['durations'][b-1]}")
