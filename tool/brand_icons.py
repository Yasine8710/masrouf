"""Draws the Masrouf launcher icons (the Kalima mark, white on plum) for Android and iOS.
The coin slot is cut out of the mark, so the background shows through it.

Run from the repo root: python tool/brand_icons.py
Source of the shape: assets/brand/masrouf-mark.svg (same coordinates).
"""
import json
import math
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
IOS = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"

PLUM = (0x1C, 0x0A, 0x1F)  # AppColors.plum
WHITE = (0xFF, 0xFF, 0xFF)
SS = 4  # supersampling for smooth edges
ICON, ICON_DY = 0.68, 4.6  # iOS + legacy Android: mark fills ~54% of the height
FG, FG_DY = 0.56, 3.0  # adaptive foreground: tail tip stays inside the safe circle


def _cubic(p0, p1, p2, p3, n=48):
    for i in range(1, n + 1):
        t = i / n
        u = 1 - t
        yield (
            u**3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0],
            u**3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1],
        )


def _outline():
    """The م-bubble outline in SVG units (viewBox 3 4 100 100)."""
    cx, cy, r = 58, 42, 28
    end = math.degrees(math.atan2(68.3 - cy, 48.4 - cx)) + 360  # arc 180° -> ~470°, clockwise
    pts = [(cx + r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a)))
           for a in (180 + (end - 180) * i / 240 for i in range(241))]
    pts += _cubic((48.4, 68.3), (44, 79), (34, 87), (20, 94))
    pts += _cubic((20, 94), (27, 82), (30, 66), (30, 42))
    return pts


def draw(px, mark, bg=None, corner=0.0, dy=0.0):
    """px: output size. mark: share of the canvas the 100-unit box fills.
    bg: background colour or None for transparent. corner: corner radius share.
    dy: shift down in SVG units. The loop carries most of the weight, so a
    box-centred mark looks high; dy moves its visual centre to just above middle."""
    s = px * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if bg:
        d.rounded_rectangle((0, 0, s - 1, s - 1), radius=int(s * corner), fill=bg)
    unit = s * mark / 100
    off = s * (1 - mark) / 2

    def tf(x, y):
        return ((x - 3) * unit + off, (y - 4 + dy) * unit + off)

    mask = Image.new("L", (s, s), 0)
    m = ImageDraw.Draw(mask)
    m.polygon([tf(x, y) for x, y in _outline()], fill=255)
    m.rounded_rectangle((*tf(43.5, 37.5), *tf(72.5, 44.5)), radius=3.5 * unit, fill=0)
    img.paste(WHITE, (0, 0, s, s), mask)
    return img.resize((px, px), Image.LANCZOS)


def main():
    # iOS: full-bleed plum, no alpha (App Store rejects transparency).
    images = json.loads((IOS / "Contents.json").read_text())["images"]
    for name, px in {i["filename"]: round(float(i["size"].split("x")[0]) * int(i["scale"][0]))
                     for i in images}.items():
        draw(px, ICON, PLUM, dy=ICON_DY).convert("RGB").save(IOS / name)

    dens = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    for name, k in dens.items():
        # Legacy icon (Android < 8): rounded plum square.
        draw(round(48 * k), ICON, PLUM, corner=0.2, dy=ICON_DY).save(RES / f"mipmap-{name}/ic_launcher.png")
        # Adaptive foreground: 108dp canvas, mark inside the 66dp safe circle.
        # Also used as the monochrome layer for Android 13 themed icons.
        draw(round(108 * k), FG, dy=FG_DY).save(RES / f"mipmap-{name}/ic_launcher_foreground.png")

    # Self-check: sizes, no alpha on iOS, colours where the shape says.
    big = Image.open(IOS / "Icon-App-1024x1024@1x.png")
    assert big.size == (1024, 1024) and big.mode == "RGB"
    u, o = 1024 * ICON / 100, 1024 * (1 - ICON) / 2

    def at(x, y):
        return big.getpixel((int((x - 3) * u + o), int((y - 4 + ICON_DY) * u + o)))

    assert big.getpixel((4, 4)) == PLUM
    assert at(58, 20) == WHITE, at(58, 20)  # top of the loop
    assert at(58, 41) == PLUM, at(58, 41)  # coin slot, cut out
    assert at(26, 88) == WHITE, at(26, 88)  # tail
    assert at(40, 90) == PLUM, at(40, 90)  # beside the tail
    fg = Image.open(RES / "mipmap-xxxhdpi/ic_launcher_foreground.png")
    assert fg.size == (432, 432) and fg.getpixel((0, 0))[3] == 0
    alpha = fg.split()[3].load()
    reach = max(math.hypot(x - 216, y - 216) for y in range(432) for x in range(432) if alpha[x, y] > 8) / 4
    assert reach <= 33, f"foreground reaches {reach:.1f}dp, safe circle is 33dp"
    gray = big.convert("L").load()
    white = [(x, y) for y in range(0, 1024, 4) for x in range(0, 1024, 4) if gray[x, y] > 128]
    cy = sum(y for _, y in white) / len(white)
    assert 0 < 512 - cy < 40, f"visual centre {cy:.0f}px, want just above 512"
    assert Image.open(RES / "mipmap-mdpi/ic_launcher.png").size == (48, 48)
    print("ok", len(images), "ios entries,", 2 * len(dens), "android files,",
          f"safe reach {reach:.1f}dp, visual centre y {cy:.0f}/1024")


if __name__ == "__main__":
    main()
