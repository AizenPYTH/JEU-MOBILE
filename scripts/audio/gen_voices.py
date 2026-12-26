#!/usr/bin/env python3
"""Voice messages of the cases, generated with the ElevenLabs API.

    export ELEVENLABS_API_KEY=...            # never written, never printed
    python3 scripts/audio/gen_voices.py --dry-run
    python3 scripts/audio/gen_voices.py --only vm_001_maman --takes 2

Reads voices.json (case, character, voice_id, text, settings). The acting tags of the text
([worried], [exhales]...) are for the voice only: `transcript()` removes them, and that is the text
the player reads. For each take it writes, in scripts/audio/voices_out/ (not in git):
    <id>_take<N>_raw.mp3     what the API returned
    <id>_take<N>_phone.m4a   mono, narrow band, light background noise (needs ffmpeg)

An existing raw file is never generated again (it would be paid twice) without --force. The estimated
cost is printed before anything is sent. An error of the API stops the script with its exact message.
API: POST /v1/text-to-speech/{voice_id} (https://api.elevenlabs.io/openapi.json).
"""
import argparse
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE / "voices_out"
API = "https://api.elevenlabs.io"
OUTPUT_FORMAT = "mp3_44100_128"
# Published API price of eleven_v4: 1 credit per character, 0.08 $ per 1 000 characters.
CREDITS_PER_CHARACTER = 1.0
DOLLARS_PER_1000 = 0.08


def transcript(text):
    """The words alone: what the player reads."""
    return re.sub(r"\s+", " ", re.sub(r"\[[^\]]*\]", "", text)).strip()


def request(path, key, body=None):
    headers = {"xi-api-key": key}
    if body is not None:
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(API + path, headers=headers,
                                 data=None if body is None else json.dumps(body).encode())
    try:
        with urllib.request.urlopen(req, timeout=180) as answer:
            return answer.read()
    except urllib.error.HTTPError as error:
        sys.exit(f"L'API a répondu HTTP {error.code} :\n{error.read().decode(errors='replace')}")
    except urllib.error.URLError as error:
        sys.exit(f"API injoignable : {error.reason}")


def phone_version(raw, target):
    """Like a voice message recorded on a phone: mono, 250-3 600 Hz, compressed, faint room noise."""
    graph = (
        "[0:a]aformat=channel_layouts=mono,highpass=f=250,lowpass=f=3600,"
        "acompressor=threshold=-22dB:ratio=3:attack=8:release=160,loudnorm=I=-18:TP=-2:LRA=9,"
        "aresample=16000[voice];"
        "anoisesrc=color=pink:sample_rate=16000:amplitude=0.012:seed=7,highpass=f=180,lowpass=f=3000[room];"
        "[voice][room]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.9[out]"
    )
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(raw), "-filter_complex", graph, "-map", "[out]",
                    "-ac", "1", "-ar", "16000", "-c:a", "aac", "-b:a", "32k", str(target)], check=True)


def seconds(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
                         check=True, capture_output=True, text=True).stdout
    return float(out)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", action="append", help="id of a voice message (can be repeated)")
    parser.add_argument("--takes", type=int, default=1)
    parser.add_argument("--force", action="store_true", help="generate again what already exists (paid again)")
    parser.add_argument("--dry-run", action="store_true", help="show the list and the cost, send nothing")
    parser.add_argument("--lines", default="voices.json", help="voices_en.json for the English recordings")
    args = parser.parse_args()

    config = json.loads((HERE / args.lines).read_text(encoding="utf-8"))
    entries = [v for v in config["voices"] if not args.only or v["id"] in args.only]
    unknown = set(args.only or []) - {v["id"] for v in entries}
    if unknown:
        sys.exit(f"Inconnu dans voices.json : {', '.join(sorted(unknown))}")

    for entry in [v for v in entries if not v["voice_id"]]:
        print(f"- {entry['id']} : aucune voix choisie (voice_id vide), ignoré")
    entries = [v for v in entries if v["voice_id"]]
    suffix = "" if config["language"] == "fr" else "_" + config["language"]

    jobs = []
    for entry in entries:
        for take in range(1, args.takes + 1):
            raw = OUT / f"{entry['id']}{suffix}_take{take}_raw.mp3"
            if raw.exists() and not args.force:
                print(f"= {raw.name} existe déjà (--force pour le refaire)")
            else:
                jobs.append((entry, take, raw))

    for entry, take, _ in jobs:
        print(f"+ {entry['id']} prise {take} · {entry['character']} · {len(entry['text'])} caractères")
        print(f"  transcription : {transcript(entry['text'])}")
    characters = sum(len(entry["text"]) for entry, _, _ in jobs)
    print(f"Coût estimé : {len(jobs)} génération(s), {characters} caractères, "
          f"≈ {characters * CREDITS_PER_CHARACTER:.0f} crédits (≈ {characters * DOLLARS_PER_1000 / 1000:.3f} $)")
    if args.dry_run or not jobs:
        return

    key = os.environ.get("ELEVENLABS_API_KEY")
    if not key:
        sys.exit("La variable d'environnement ELEVENLABS_API_KEY n'est pas définie.")
    OUT.mkdir(exist_ok=True)
    query = urllib.parse.urlencode({"output_format": OUTPUT_FORMAT})
    for entry, take, raw in jobs:
        audio = request(f"/v1/text-to-speech/{entry['voice_id']}?{query}", key, {
            "text": entry["text"],
            "model_id": config["model"],
            "language_code": config["language"],
            "voice_settings": entry["settings"],
            "seed": take,
        })
        raw.write_bytes(audio)
        phone = raw.with_name(raw.name.replace("_raw.mp3", "_phone.m4a"))
        phone_version(raw, phone)
        print(f"✓ {raw.name} et {phone.name} · {seconds(raw):.1f} s")


if __name__ == "__main__":
    main()
