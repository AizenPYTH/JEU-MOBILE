"""Every portrait of the game side by side, then every photo (out/all_portraits.jpg, out/all_photos.jpg)."""
import json
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).parent
OUT = HERE / "out"


def sheet(entries, name, columns, width, height):
    rows = -(-len(entries) // columns)
    page = Image.new("RGB", (columns * width, rows * (height + 18)), "#1b1510")
    pen = ImageDraw.Draw(page)
    for index, entry in enumerate(entries):
        x, y = index % columns * width, index // columns * (height + 18)
        picture = Image.open(OUT / f"{entry['case']}_{entry['id']}_take{entry['take']}.png").convert("RGB")
        picture.thumbnail((width - 6, height - 4))
        page.paste(picture, (x + (width - picture.width) // 2, y + (height - picture.height) // 2))
        pen.text((x + 6, y + height), f"{entry['number']} {entry['id'].replace('portrait_', '')}", fill="#efe7da")
    page.save(OUT / name, quality=88)


entries = [e for e in json.loads((HERE / "images.json").read_text())["images"] if not e.get("base")]
sheet([e for e in entries if e["kind"] == "portrait"], "all_portraits.jpg", 7, 270, 338)
sheet([e for e in entries if e["kind"] == "photo"], "all_photos.jpg", 8, 240, 240)
