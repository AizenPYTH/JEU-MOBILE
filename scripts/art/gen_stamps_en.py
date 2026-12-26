#!/usr/bin/env python3
"""The four printed stamps in English, drawn from the French ones: same frame, same ink, same letters.

    python3 scripts/art/gen_stamps_en.py      writes Stamps/<name>_en.imageset
"""
import json
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont

UI = Path(__file__).resolve().parents[2] / "ScreenshotKit/Sources/ScreenshotUI/Resources"
STAMPS = UI / "Art.xcassets/Stamps"
WORDS = {"stamp_resolu_rouge_marque": "SOLVED", "stamp_non_resolu_noir_marque": "UNSOLVED",
         "stamp_confidentiel_rouge_marque": "CONFIDENTIAL", "stamp_element_cle_rouge_marque": "KEY EVIDENCE"}
FRENCH = {"stamp_resolu_rouge_marque": 6, "stamp_non_resolu_noir_marque": 10,
          "stamp_confidentiel_rouge_marque": 12, "stamp_element_cle_rouge_marque": 11}
FRAME = 24  # the two lines of the border, in pixels


def columns(alpha):
    """First and last inked column inside the border, and the height of the letters without accent."""
    inner = alpha.crop((FRAME + 6, FRAME + 6, alpha.width - FRAME - 6, alpha.height - FRAME - 6)).point(lambda v: 255 * (v > 90))
    box = inner.getbbox()
    return box[0] + FRAME + 6, box[2] + FRAME + 6, box[3] + FRAME + 6


for name, word in WORDS.items():
    source = Image.open(STAMPS / f"{name}.imageset/{name}.png").convert("RGBA")
    alpha = source.getchannel("A")
    left, right, base = columns(alpha)
    step = (right - left) / (FRENCH[name] - 0.12)
    width = round(source.width + step * (len(word) - FRENCH[name]))
    # The border, cut in its middle to the new width.
    half = width // 2
    frame = Image.new("L", (width, source.height))
    frame.paste(alpha.crop((0, 0, half, source.height)), (0, 0))
    frame.paste(alpha.crop((source.width - (width - half), 0, source.width, source.height)), (half, 0))
    ImageDraw.Draw(frame).rectangle((FRAME, FRAME, width - FRAME, source.height - FRAME), fill=0)
    # The letters: capitals of the same height, one per slot.
    path, size = str(UI / "Fonts/IBMPlexMono-700.ttf"), 10
    while -ImageFont.truetype(path, size).getbbox("E", anchor="ls")[1] < 69:
        size += 1
    font = ImageFont.truetype(path, size)
    letters = Image.new("L", (width, source.height))
    pen = ImageDraw.Draw(letters)
    first = (width - step * len(word)) / 2 + step / 2
    for i, letter in enumerate(word):
        pen.text((first + i * step, base), letter, font=font, fill=255, anchor="ms")
    # The worn ink of the French stamp (its own specks), over the letters.
    noise = Image.effect_noise((width // 4, source.height // 4), 60).resize((width, source.height), Image.BICUBIC)
    grain = noise.point(lambda v: 215 if v > 62 else 40)
    letters = ImageChops.multiply(letters, grain)
    ink = max(source.getcolors(source.width * source.height), key=lambda c: c[0] if c[1][3] > 200 else 0)[1][:3]
    out = Image.new("RGBA", (width, source.height), ink + (0,))
    out.putalpha(ImageChops.lighter(frame, letters))
    folder = STAMPS / f"{name}_en.imageset"
    folder.mkdir(exist_ok=True)
    out.save(folder / f"{name}_en.png", optimize=True)
    (folder / "Contents.json").write_text(json.dumps({"images": [{"filename": f"{name}_en.png", "idiom": "universal", "scale": "3x"}],
                                                      "info": {"author": "xcode", "version": 1}}, indent=2) + "\n")
    print(name, word, out.size, "letters", size, "step", round(step, 1), "base", base)
