"""Case #004 : the necklace of p_vitrine_1752 has exactly 41 pearls and no visible clasp.

No image model counts reliably: the empty display case comes from gen_images.py
(p_vitrine_1752_base), and the string of pearls is laid here, one by one.

  python3 scripts/images/pearls.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

OUT = Path(__file__).parent / "out"
COUNT = 41
BOX = (170, 215, 990, 1308)
SIZE = (1152, 1536)
OVER = 2


def curve(t):
    """The string as it hangs, in base pixels: it starts and ends behind the neck."""
    p = np.array([[504, 540], [452, 890], [710, 890], [658, 540]], float)
    t = t[:, None]
    return (1 - t) ** 3 * p[0] + 3 * (1 - t) ** 2 * t * p[1] + 3 * (1 - t) * t ** 2 * p[2] + t ** 3 * p[3]


def pearl(radius, rng):
    n = int(radius) + 2
    y, x = np.mgrid[-n:n + 1, -n:n + 1] / radius
    r = np.sqrt(x * x + y * y)
    z = np.sqrt(np.clip(1 - r * r, 0, 1))
    light = np.clip(-0.25 * x - 0.72 * y + 0.65 * z, 0, 1)
    bounce = 0.10 * np.clip(y, 0, 1) * (1 - z)
    shade = 0.34 + 0.62 * light ** 0.8 + bounce
    tint = np.array([0.97, 0.925, 0.86]) * (1 + rng.uniform(-0.03, 0.03))
    rgb = shade[..., None] * tint + 0.10 * (1 - z)[..., None] * np.array([0.5, 0.42, 0.45])
    for hx, hy, s, a in ((-0.22, -0.48, 0.13, 0.65), (0.25, -0.50, 0.10, 0.40)):
        rgb += (a * np.exp(-((x - hx) ** 2 + (y - hy) ** 2) / (2 * s * s)))[..., None]
    return np.clip(rgb, 0, 1), np.clip((1 - r) * radius + 0.5, 0, 1)


def main():
    rng = np.random.default_rng(4)
    base = Image.open(OUT / "case_004_p_vitrine_1752_base_take1.png").convert("RGB").crop(BOX)
    full = (SIZE[0] * OVER, SIZE[1] * OVER)
    canvas = np.asarray(base.resize(full, Image.LANCZOS), float) / 255
    scale = full[0] / (BOX[2] - BOX[0])
    points = (curve(np.linspace(0, 1, 4000)) - BOX[:2]) * scale
    along = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(points, axis=0).T))])
    # Graduated string: the biggest pearl is at the middle.
    weight = 0.74 + 0.40 * np.cos(np.linspace(-1, 1, COUNT) * np.pi / 2) ** 1.5
    size = weight * along[-1] / weight.sum()
    centres = [np.array([np.interp(d, along, points[:, i]) for i in (0, 1)]) for d in np.cumsum(size) - size / 2]
    shadow, layer, mask = np.zeros(canvas.shape[:2]), np.zeros_like(canvas), np.zeros(canvas.shape[:2])
    for (cx, cy), d in zip(centres, size):
        rgb, alpha = pearl(d / 2 * 0.985, rng)
        n = alpha.shape[0] // 2
        x, y = int(round(cx)), int(round(cy))
        part = np.s_[y - n:y + n + 1, x - n:x + n + 1]
        layer[part] = rgb * alpha[..., None] + layer[part] * (1 - alpha[..., None])
        mask[part] = np.maximum(mask[part], alpha)
        low = np.s_[y - n + int(d * .4):y + n + 1 + int(d * .4), x - n:x + n + 1]
        shadow[low] = np.maximum(shadow[low], alpha)
    blur = Image.fromarray((shadow * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(12))
    canvas *= 1 - 0.75 * (np.asarray(blur, float) / 255)[..., None]
    canvas = canvas * (1 - mask[..., None]) + layer * mask[..., None] 
    picture = Image.fromarray((np.clip(canvas, 0, 1) * 255).astype("uint8")).resize(SIZE, Image.LANCZOS)
    picture = picture.filter(ImageFilter.GaussianBlur(0.8))
    noisy = np.asarray(picture, float) + rng.normal(0, 2.2, (SIZE[1], SIZE[0], 1))
    Image.fromarray(np.clip(noisy, 0, 255).astype("uint8")).save(OUT / "case_004_p_vitrine_1752_take1.png")
    print(COUNT, "perles")


if __name__ == "__main__":
    main()
