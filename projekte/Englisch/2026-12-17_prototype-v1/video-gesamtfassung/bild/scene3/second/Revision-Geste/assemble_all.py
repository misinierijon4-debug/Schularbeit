#!/usr/bin/env python3
"""Materialize both non-destructive picture patches with one command."""
import argparse, subprocess, sys, tempfile
from pathlib import Path

here = Path(__file__).resolve().parent
cli = argparse.ArgumentParser(description=__doc__)
cli.add_argument('original', type=Path, help='Untouched 5,775-frame scene 3 master')
cli.add_argument('output', type=Path, help='Unused output .mp4 path')
args = cli.parse_args()
out = args.output.resolve()
if out.exists() or out.suffix.lower() != '.mp4':
    cli.error('Choose a new .mp4 name; no existing file will be overwritten.')
out.parent.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix='szene3-beide-', dir=out.parent) as tmp:
    step1 = Path(tmp)/'Buchschluss.mp4'
    subprocess.run([sys.executable, str(here.parent/'Revision-Buch'/'assemble.py'),
                    str(args.original.resolve()), str(step1)], check=True)
    subprocess.run([sys.executable, str(here/'assemble.py'), str(step1), str(out)], check=True)
