"""Modell und Studio-Dateien aus der Geometrie und den beiden Texturen bauen."""
import os
from pathlib import Path
import runpy

werkstatt = Path(__file__).resolve().parent
ziel = werkstatt.parent / 'Studio'
os.chdir(ziel)
werte = runpy.run_path(str(werkstatt / 'direktor.py'))
runpy.run_path(str(werkstatt / 'ausgabe.py'), init_globals=werte)
runpy.run_path(str(werkstatt / 'make.py'))
