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
import base64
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


def speak(entry, config, take, key, raw):
    """One generation. With "align", the time of every character is kept beside it (for the pieces of #010)."""
    query = urllib.parse.urlencode({"output_format": OUTPUT_FORMAT})
    body = {"text": entry.get("say", entry["text"]), "model_id": config["model"], "language_code": config["language"],
            "voice_settings": entry["settings"], "seed": take}
    if entry.get("align"):
        answer = json.loads(request(f"/v1/text-to-speech/{entry['voice_id']}/with-timestamps?{query}", key, body))
        raw.with_suffix(".json").write_text(json.dumps(answer["alignment"], ensure_ascii=False), encoding="utf-8")
        raw.write_bytes(base64.b64decode(answer["audio_base64"]))
    else:
        raw.write_bytes(request(f"/v1/text-to-speech/{entry['voice_id']}?{query}", key, body))


def paste(entry, take, suffix, raw):
    """#010: the made-up message is really cut out of the three others. Costs nothing."""
    parts, graph = [], []
    for number, (source, words) in enumerate(entry["pieces"]):
        file = OUT / f"{source}{suffix}_take{take}_raw.mp3"
        times = json.loads(file.with_suffix(".json").read_text(encoding="utf-8"))
        text = "".join(times["characters"]).lower()
        first = text.index(words.lower())
        last = first + len(words.rstrip(".,")) - 1
        start = max(0, times["character_start_times_seconds"][first] - 0.03)
        end = times["character_end_times_seconds"][last] + 0.05
        parts += ["-i", str(file)]
        graph.append(f"[{number}:a]atrim={start:.3f}:{end:.3f},asetpts=PTS-STARTPTS,"
                     f"loudnorm=I=-18:TP=-2:LRA=9,aresample=44100,apad=pad_dur=0.28[p{number}]")
    joined = "".join(f"[p{i}]" for i in range(len(entry["pieces"])))
    graph.append(f"{joined}concat=n={len(entry['pieces'])}:v=0:a=1[out]")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *parts, "-filter_complex", ";".join(graph), "-map", "[out]",
                    "-b:a", "128k", str(raw)], check=True)


def village(raw, rate=44100):
    """#023: behind the voice, a sea out of a sound library (the same seagull every 9 s) and a village bell
    that strikes nine, then nine again. Everything is computed here: no recording, no music."""
    import numpy
    words = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(raw), "-ac", "1", "-ar", str(rate), "-f", "f32le", "-"],
                           check=True, capture_output=True).stdout
    voice = numpy.frombuffer(words, dtype=numpy.float32)
    gap, first, second = 1.15, 1.2, 14.2
    total = int(rate * max(second + 9 * gap + 2.5, len(voice) / rate + 1))
    noise = numpy.random.default_rng(23).normal(size=total)
    time = numpy.arange(total) / rate
    smooth = numpy.convolve(noise, numpy.ones(60) / 60, "same")
    out = smooth * (0.10 + 0.12 * numpy.sin(numpy.pi * time / 6.5) ** 4)
    out[int(0.6 * rate):int(0.6 * rate) + len(voice)] += voice[:total - int(0.6 * rate)] * 0.9
    for start in [first + gap * i for i in range(9)] + [second + gap * i for i in range(9)]:
        t = numpy.arange(int(2.6 * rate)) / rate
        strike = sum(a * numpy.sin(2 * numpy.pi * 392 * r * t) * numpy.exp(-t * d) for r, a, d in
                     ((0.5, .5, 1.1), (1, 1, 1.6), (1.19, .6, 2.2), (1.5, .4, 2.8), (2, .7, 3.4), (2.67, .3, 5), (4.1, .2, 8)))
        at = int(start * rate)
        piece = strike[:max(0, total - at)] * numpy.minimum(1, t[:max(0, total - at)] * 400)
        out[at:at + len(piece)] += piece * 0.085
    for start in numpy.arange(3.0, total / rate - 1, 9.0):
        for shift in (0, 0.33, 0.62):
            t = numpy.arange(int(0.26 * rate)) / rate
            cry = numpy.sin(2 * numpy.pi * (1900 * t - 1500 * t ** 2)) * numpy.sin(numpy.pi * t / 0.26) ** 2
            at = int((start + shift) * rate)
            out[at:at + len(cry)] += cry[:max(0, total - at)] * 0.05
    out = out / max(1.0, float(abs(out).max()) / 0.95)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(rate), "-ac", "1", "-i", "-", "-b:a", "128k", str(raw)],
                   input=out.astype(numpy.float32).tobytes(), check=True)


def phone_version(raw, target, pitch=0):
    """Like a voice message recorded on a phone: mono, 250-3 600 Hz, compressed, faint room noise."""
    # A few semitones, at the same speed: the same voice, older or younger.
    ratio = 2 ** (pitch / 12)
    shift = f"aresample=44100,asetrate={44100 * ratio:.0f},aresample=44100,atempo={1 / ratio:.5f}," if pitch else ""
    graph = (
        f"[0:a]{shift}aformat=channel_layouts=mono,highpass=f=250,lowpass=f=3600,"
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
    jobs.sort(key=lambda job: bool(job[0].get("pieces")))
    characters = sum(len(entry["text"]) for entry, _, _ in jobs if not entry.get("pieces"))
    print(f"Coût estimé : {len(jobs)} génération(s), {characters} caractères, "
          f"≈ {characters * CREDITS_PER_CHARACTER:.0f} crédits (≈ {characters * DOLLARS_PER_1000 / 1000:.3f} $)")
    if args.dry_run or not jobs:
        return

    key = os.environ.get("ELEVENLABS_API_KEY")
    if not key:
        sys.exit("La variable d'environnement ELEVENLABS_API_KEY n'est pas définie.")
    OUT.mkdir(exist_ok=True)
    for entry, take, raw in jobs:
        if entry.get("pieces"):
            paste(entry, take, suffix, raw)
        else:
            speak(entry, config, take, key, raw)
            if entry.get("village"):
                village(raw)
        phone = raw.with_name(raw.name.replace("_raw.mp3", "_phone.m4a"))
        phone_version(raw, phone, entry.get("pitch", 0))
        print(f"✓ {raw.name} et {phone.name} · {seconds(raw):.1f} s")


if __name__ == "__main__":
    main()
