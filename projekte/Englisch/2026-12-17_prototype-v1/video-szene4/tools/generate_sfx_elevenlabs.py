#!/usr/bin/env python3
"""Generate Scene 4 sound effects via ElevenLabs Sound Effects API (no voice generation)."""
import json
import os
import sys
import time
from pathlib import Path
import requests

ROOT = Path(__file__).resolve().parents[1]
SFX_DIR = ROOT / "public" / "audio" / "sfx"
MANIFEST = SFX_DIR / "sfx-manifest.json"
API_URL = "https://api.elevenlabs.io/v1/sound-generation"

SFX_SPECS = [
    {
        "id": "lab_room_tone",
        "duration_seconds": 22.0,
        "prompt_influence": 0.45,
        "prompt": "Subtle night laboratory room tone, deep quiet electrical transformer hum, faint distant server rack ventilation and dark empty room air, moody thriller ambience, very steady and clean, no music, no voices",
    },
    {
        "id": "terminal_keyclicks",
        "duration_seconds": 4.0,
        "prompt_influence": 0.55,
        "prompt": "Series of clean crisp mechanical computer keyboard key clicks and spacebar press in a quiet dark room, close microphone, dry distinct separated keystrokes, no music, no voices",
    },
    {
        "id": "book_slam_desk",
        "duration_seconds": 2.5,
        "prompt_influence": 0.55,
        "prompt": "Heavy worn hardcover book slammed hard onto a solid metal and glass laboratory desk, sharp flat slap with slight desk rattle and metal desk lamp wobble vibration, close foley, no voices",
    },
    {
        "id": "paper_rustle_turn",
        "duration_seconds": 3.5,
        "prompt_influence": 0.5,
        "prompt": "Crisp paper contract pages rustling softly in hands followed by sudden startled clothing movement and quick shoe pivot on a smooth laboratory floor, realistic close foley, no voices",
    },
    {
        "id": "footsteps_lab_slow",
        "duration_seconds": 6.0,
        "prompt_influence": 0.55,
        "prompt": "Slow deliberate individual leather shoe footsteps on a hard smooth laboratory tile floor, clear heel toe impacts with subtle room resonance, distinct pauses between steps, quiet room, no voices",
    },
    {
        "id": "phone_grab",
        "duration_seconds": 1.8,
        "prompt_influence": 0.55,
        "prompt": "Smartphone quickly snatched from a hand, subtle sleeve fabric brush and crisp plastic hand contact, close foley in a quiet room, no voices",
    },
    {
        "id": "phone_place_desk",
        "duration_seconds": 1.8,
        "prompt_influence": 0.6,
        "prompt": "Smartphone placed firmly flat onto a hard smooth metal and glass laboratory desk surface, single crisp solid tap and settle, close dry foley, no voices",
    },
    {
        "id": "v2_boot_hum",
        "duration_seconds": 5.0,
        "prompt_influence": 0.5,
        "prompt": "Small electronic prototype hardware powering up, soft rising low frequency electrical hum and gentle subtle digital processor initialization tone, realistic dark laboratory equipment, restrained, no music",
    },
    {
        "id": "v2_led_pulse",
        "duration_seconds": 2.2,
        "prompt_influence": 0.55,
        "prompt": "Single soft subtle electronic heartbeat pulse from a glowing hardware indicator LED, gentle warm low resonant double thump, intimate quiet lab room, minimal and delicate, no music",
    },
    {
        "id": "cable_touch_rustle",
        "duration_seconds": 2.0,
        "prompt_influence": 0.55,
        "prompt": "Fingers nervously gripping a thick rubber power cable plugged into an electronics box, subtle rubber squeak and tense plastic connector creak, extreme close foley, no voices",
    },
    {
        "id": "cable_rip_spark",
        "duration_seconds": 2.5,
        "prompt_influence": 0.6,
        "prompt": "Thick power cable violently yanked out of a metal electronics socket, crisp plug tug followed immediately by a sharp electric arc spark snap and brief dying crackle, close intense foley, no voices",
    },
    {
        "id": "v2_power_drop",
        "duration_seconds": 1.8,
        "prompt_influence": 0.55,
        "prompt": "Small electronic hardware box abruptly losing power, brief subtle relay click and faint dying electrical capacitor droop fading rapidly to complete silence, close foley",
    },
    {
        "id": "chair_shove_creak",
        "duration_seconds": 3.0,
        "prompt_influence": 0.55,
        "prompt": "Person forcefully pushed down into a heavy padded leather office swivel chair, quick fabric grab followed by heavy thud into seat cushion and metallic chair spring creak, realistic foley, no voices",
    },
    {
        "id": "jacket_strip_cloth",
        "duration_seconds": 3.0,
        "prompt_influence": 0.55,
        "prompt": "Tailored wool suit blazer smoothly pulled and slid off shoulders, crisp heavy cloth rustle and tailored fabric friction, close quiet room foley, no voices",
    },
    {
        "id": "lapel_brush",
        "duration_seconds": 2.0,
        "prompt_influence": 0.55,
        "prompt": "Hands briefly smoothing and adjusting crisp wool suit jacket lapels, two neat soft fabric tugs, close quiet studio foley, no voices",
    },
    {
        "id": "ragged_breath_gasp",
        "duration_seconds": 3.0,
        "prompt_influence": 0.65,
        "prompt": "Very quiet voiceless nervous breathing in a silent dark room, two faint shaky shallow inhalations and soft trembling air exhales through an open dry mouth, purely air sound, zero voice, no groan, no scream, no words, intimate close microphone foley",
    },
    {
        "id": "laptop_lift",
        "duration_seconds": 2.0,
        "prompt_influence": 0.55,
        "prompt": "Aluminum laptop lifted up off a smooth metal desk with subtle rubber feet release and light chassis handling click, close quiet room foley, no voices",
    },
    {
        "id": "enter_key_confirm",
        "duration_seconds": 1.8,
        "prompt_influence": 0.6,
        "prompt": "Single deliberate firm mechanical keyboard Enter key press down and crisp switch click release, followed by a very faint cold low terminal confirmation blip, extreme close up foley",
    },
    {
        "id": "power_outage_blackout",
        "duration_seconds": 5.0,
        "prompt_influence": 0.6,
        "prompt": "Sudden heavy electrical circuit breaker clunk tripping off laboratory power, desk lamp buzzing out and deep industrial electrical grid transformer winding down slowly into dark heavy silence, realistic thriller sound effect",
    },
    {
        "id": "distant_city_sirens",
        "duration_seconds": 6.0,
        "prompt_influence": 0.55,
        "prompt": "Very distant muffled city emergency police and ambulance sirens echoing faintly far away outside thick concrete building walls at night, eerie quiet aftermath, subtle atmospheric",
    },
    {
        "id": "footsteps_run_escape",
        "duration_seconds": 5.0,
        "prompt_influence": 0.55,
        "prompt": "Urgent hurried footsteps of two people rushing across a hard smooth laboratory tile floor toward a doorway, quick shoe scuffs and rapid steps receding slightly into room depth, realistic thriller foley, no voices",
    },
    {
        "id": "lab_door_open",
        "duration_seconds": 2.2,
        "prompt_influence": 0.6,
        "prompt": "Heavy metallic laboratory sliding door quickly rolled open along an overhead metal rail with mechanical latch release and hollow metal slide, medium room distance, no voices",
    },
    {
        "id": "lab_door_slam",
        "duration_seconds": 2.5,
        "prompt_influence": 0.6,
        "prompt": "Heavy metallic laboratory sliding door slammed shut hard along its metal track with a solid heavy thud, firm latch lock and brief dark room reverberation, medium distance, no voices",
    },
    {
        "id": "laptop_lid_close",
        "duration_seconds": 1.8,
        "prompt_influence": 0.6,
        "prompt": "Sleek aluminum laptop screen lid firmly shut closed with a single crisp damped magnetic snap into complete silence, close dry foley, no voices",
    },
]


def main():
    api_key = os.environ.get("ELEVENLABS_API_KEY")
    if not api_key:
        raise SystemExit("ELEVENLABS_API_KEY not set in environment.")
    SFX_DIR.mkdir(parents=True, exist_ok=True)
    manifest = {}
    if MANIFEST.is_file():
        manifest = json.loads(MANIFEST.read_text())

    headers = {
        "xi-api-key": api_key,
        "Content-Type": "application/json",
    }

    force = "--force" in sys.argv
    only = {a for a in sys.argv[1:] if not a.startswith("--")}

    for spec in SFX_SPECS:
        sid = spec["id"]
        if only and sid not in only:
            continue
        target = SFX_DIR / f"{sid}.mp3"
        if target.is_file() and target.stat().st_size > 2000 and not force:
            print(f"SKIP {sid} (already exists, {target.stat().st_size} bytes)")
            continue
        payload = {
            "text": spec["prompt"],
            "duration_seconds": spec["duration_seconds"],
            "prompt_influence": spec["prompt_influence"],
        }
        print(f"GEN  {sid} ({spec['duration_seconds']}s)...", flush=True)
        resp = requests.post(
            f"{API_URL}?output_format=mp3_44100_128",
            headers=headers,
            json=payload,
            timeout=90,
        )
        if resp.status_code != 200:
            raise SystemExit(f"ERROR {sid}: HTTP {resp.status_code}: {resp.text[:300]}")
        target.write_bytes(resp.content)
        manifest[sid] = {
            "file": f"public/audio/sfx/{sid}.mp3",
            "duration_seconds": spec["duration_seconds"],
            "prompt_influence": spec["prompt_influence"],
            "prompt": spec["prompt"],
            "bytes": len(resp.content),
            "generated_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        }
        MANIFEST.write_text(json.dumps(manifest, indent=2) + "\n")
        print(f"OK   {sid} ({len(resp.content)} bytes)", flush=True)

    print(f"DONE: {len(manifest)} SFX assets in {SFX_DIR}")


if __name__ == "__main__":
    main()
