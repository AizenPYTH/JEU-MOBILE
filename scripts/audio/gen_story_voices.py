#!/usr/bin/env python3
"""The voices of the story's scenes, generated with the ElevenLabs API.

    export ELEVENLABS_API_KEY=...            # never written, never printed
    python3 scripts/audio/gen_story_voices.py --dry-run
    python3 scripts/audio/gen_story_voices.py            # [--scene S01-01B]  [--lines story_lines_en.json]

One request per scene and character, so that a character sounds the same from one line to the next;
the recording is then cut at the silences between two lines (the API gives the time of each
character). A line that names the player is recorded without the name; a line that agrees with them
has three recordings (.m .f .n). `--write` fills the `voice` of each line in the story's files.
Raw answers stay in voices_out/ (not in git) and are never paid twice without --force.
"""
import argparse, array, base64, json, os, re, subprocess, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gen_voices import HERE, OUT, request

KIT = HERE.parents[1] / "ScreenshotKit" / "Sources"
VOICES = KIT / "ScreenshotUI" / "Resources" / "Voices"
SCENES = KIT / "StoryLibrary" / "Resources" / "Story" / "scenes"
GAP = "\n\n"


def name(key):
    """« S01-01B#l_phone » → « st_s0101b_l_phone »; « …#a_new.m » → « st_s0201_a_new_m »."""
    scene, line = key.split("#")
    return "st_" + scene.replace("-", "").lower() + "_" + line.replace(".", "_")


def speakers():
    found = {}
    for file in sorted(SCENES.glob("*.json")):
        for scene in json.loads(file.read_text(encoding="utf-8"))["scenes"]:
            for node in scene.get("dialogue", []):
                found[scene["id"] + "#" + node["id"]] = node["speaker"]
    return found


def cut(raw, start, end, target):
    """A clean line, spoken in the room: silences trimmed, even loudness, mono."""
    graph = ("highpass=f=70,silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.06,areverse,"
             "silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.12,areverse,"
             "loudnorm=I=-18:TP=-2:LRA=9,aresample=24000,afade=t=in:d=0.02")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", f"{start:.3f}", "-to", f"{end:.3f}", "-i", str(raw), "-af", graph,
                    "-ac", "1", "-c:a", "aac", "-b:a", "48k", str(target)], check=True)


def loudness(raw):
    """Peak of every 10 ms of the recording."""
    pcm = array.array("h", subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(raw), "-ac", "1", "-ar", "16000", "-f", "s16le", "-"],
                                          check=True, capture_output=True).stdout)
    return [max(map(abs, pcm[i:i + 160]), default=0) for i in range(0, len(pcm), 160)]


def pause(levels, start, end):
    """The middle of the longest silence between two moments (the API's times are a little off)."""
    a, b = max(0, int(start * 100)), min(len(levels), int(end * 100))
    best, run = (0, (start + end) / 2), 0
    for i in range(a, b + 1):
        if i < b and levels[i] < 350:
            run += 1
            continue
        if run > best[0]:
            best = (run, (i - run / 2) / 100)
        run = 0
    return best[1]


def write_names(lines):
    """`voice` of every recorded line, on its own row under `text`."""
    for file in sorted(SCENES.glob("*.json")):
        data = json.loads(file.read_text(encoding="utf-8"))
        for scene in data["scenes"]:
            for node in scene.get("dialogue", []):
                key = scene["id"] + "#" + node["id"]
                if key in lines:
                    node["voice"] = name(key)
                elif key + ".m" in lines:
                    node["voice"] = name(key) + "_{g:m|f|n}"
        file.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--scene")
    parser.add_argument("--speaker")
    parser.add_argument("--lines", default="story_lines.json")
    parser.add_argument("--out", default=str(VOICES))
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--write", action="store_true", help="write the names in the story's files, send nothing")
    args = parser.parse_args()
    script = json.loads((HERE / args.lines).read_text(encoding="utf-8"))
    if args.write:
        return write_names(script["lines"])
    who = speakers()
    suffix = "" if script["language"] == "fr" else "_" + script["language"]
    groups = {}
    for key, text in script["lines"].items():
        groups.setdefault((key.split("#")[0], who[key.split(".")[0]]), []).append((key, text))
    OUT.mkdir(exist_ok=True)
    Path(args.out).mkdir(parents=True, exist_ok=True)
    total = 0
    for (scene, speaker), lines in groups.items():
        if args.scene not in (None, scene) or args.speaker not in (None, speaker):
            continue
        text = GAP.join(t for _, t in lines)
        raw = OUT / f"{Path(args.lines).stem}_{scene}_{speaker}.mp3"
        times = raw.with_suffix(".json")
        new = args.force or not raw.exists()
        total += len(text) if new else 0
        print(f"{'+' if new else '='} {scene} {speaker} · {len(lines)} répliques · {len(text)} caractères")
        if args.dry_run:
            continue
        if new:
            key = os.environ.get("ELEVENLABS_API_KEY") or sys.exit("ELEVENLABS_API_KEY n'est pas définie.")
            answer = json.loads(request(f"/v1/text-to-speech/{script['voices'][speaker]}/with-timestamps?output_format=mp3_44100_128", key, {
                "text": text, "model_id": script["model"], "language_code": script["language"],
                "voice_settings": script["settings"], "seed": args.seed}))
            raw.write_bytes(base64.b64decode(answer["audio_base64"]))
            times.write_text(json.dumps(answer["alignment"]), encoding="utf-8")
        t = json.loads(times.read_text(encoding="utf-8"))
        starts, ends = t["character_start_times_seconds"], t["character_end_times_seconds"]
        assert "".join(t["characters"]) == text, "the times do not match the text"
        # Where each line's words are, then cut halfway between two lines.
        spans, at = [], 0
        for _, line in lines:
            words = re.search(r"\]\s*(.*)$", line)
            first = at + (words.start(1) if words else 0)
            spans.append((starts[first], ends[at + len(line) - 1]))
            at += len(line) + len(GAP)
        levels = loudness(raw)
        cuts = [max(0, spans[0][0] - 0.25)]
        cuts += [pause(levels, spans[i][1] - 0.35, spans[i + 1][0] + 0.35) for i in range(len(lines) - 1)]
        cuts += [spans[-1][1] + 1.0]
        for i, (key, _) in enumerate(lines):
            start, end = cuts[i], cuts[i + 1]
            cut(raw, start, end, Path(args.out) / (name(key) + suffix + ".m4a"))
    print(f"Coût : ≈ {total} crédits")


if __name__ == "__main__":
    main()
