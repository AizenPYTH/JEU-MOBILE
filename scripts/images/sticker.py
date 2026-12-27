#!/usr/bin/env python3
"""#009: tears the same corner off the sticker of both vans (p9_epave26, p9_epave27).

The model draws the same sticker twice, but not a tear at the same place: this script does it, from take 1
to take 2, before `gen_images.py --install`."""
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent / "out"
CENTRE = (410, 435)
TEAR = [(-12, -70), (-3, -52), (-7, -40), (11, -36), (8, -21), (27, -18), (29, -5), (60, 1)]

for name in ("p9_epave26", "p9_epave27"):
    picture = Image.open(OUT / f"case_009_{name}_take1.png").convert("RGB")
    scale, (cx, cy) = 4, CENTRE
    edge = [((cx + x) * scale, (cy + y) * scale) for x, y in TEAR]
    mask = Image.new("L", (picture.width * scale, picture.height * scale), 0)
    ImageDraw.Draw(mask).polygon(edge + [((cx + 66) * scale, (cy - 80) * scale), ((cx - 12) * scale, (cy - 80) * scale)], fill=255)
    disc = Image.new("L", mask.size, 0)
    ImageDraw.Draw(disc).ellipse([(cx - 57) * scale, (cy - 66) * scale, (cx + 57) * scale, (cy + 66) * scale], fill=255)
    mask = ImageChops.multiply(mask, disc)
    paper = Image.new("L", mask.size, 0)
    ImageDraw.Draw(paper).line(edge[1:-1], fill=235, width=int(3.2 * scale), joint="curve")
    mask = mask.resize(picture.size, Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.6))
    paper = paper.resize(picture.size, Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.7))
    # The glass just beside the sticker shows where the paper is gone.
    glass = Image.new("RGB", picture.size)
    glass.paste(picture.crop((cx + 60, cy - 90, cx + 200, cy + 60)), (cx - 20, cy - 90))
    picture.paste(glass, (0, 0), mask)
    picture.paste((214, 214, 208), (0, 0), paper)
    picture.save(OUT / f"case_009_{name}_take2.png")
