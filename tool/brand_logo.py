"""Builds the Masrouf logo lockups: Kalima mark + "masrouf" + divider + "مصروف".

Run from the repo root: python tool/brand_logo.py  (needs fonttools and uharfbuzz)
Text is stored as outlines, so the SVGs need no fonts wherever they are shown.

Spacing rules, all from the Latin x-height (xh):
- the mark's loop is centred on the x-height band; its tail drops below the baseline
- mark to word: 0.5 xh; either side of the divider: 0.75 xh
- the divider is as tall as the Latin ascender, centred on the x-height band
- Arabic is sized so its loop/tooth height equals xh, on the same baseline
"""
import pathlib

import uharfbuzz as hb
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
LATIN = ROOT / "assets/fonts/Archivo-SemiBold.ttf"
ARABIC = ROOT / "assets/fonts/Tajawal-Bold.ttf"
MARK = "M30 42A28 28 0 1 1 48.4 68.3C44 79 34 87 20 94C27 82 30 66 30 42Z"
SLOT = "M47 37.5h22a3.5 3.5 0 0 1 0 7h-22a3.5 3.5 0 0 1 0-7Z"
MARK_BOX = (20, 14, 86, 94)  # x0 y0 x1 y1 of the mark in its own units
LOOP_CY = 42


def shape(font_file, text, size, x0, base, track=0.0):
    """Shaped text as one SVG path, its end x and its ink bounds (x0, top, x1, bottom)."""
    face = hb.Face(font_file.read_bytes())
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    hb.shape(hb.Font(face), buf, {})
    tt = TTFont(font_file)
    gs, order, upm = tt.getGlyphSet(), tt.getGlyphOrder(), tt["head"].unitsPerEm
    k, x, paths = size / upm, x0, []
    bounds = BoundsPen(gs)
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        t = (k, 0, 0, -k, x + pos.x_offset * k, base - pos.y_offset * k)
        pen = SVGPathPen(gs)
        gs[order[info.codepoint]].draw(TransformPen(pen, t))
        gs[order[info.codepoint]].draw(TransformPen(bounds, t))
        paths.append(pen.getCommands())
        x += (pos.x_advance + track * upm) * k
    return " ".join(p for p in paths if p), x, bounds.bounds


def glyph_height(font_file, char, size):
    tt = TTFont(font_file)
    gs = tt.getGlyphSet()
    pen = BoundsPen(gs)
    gs[tt.getBestCmap()[ord(char)]].draw(pen)
    return pen.bounds[3] * size / tt["head"].unitsPerEm


def main():
    size, base = 64, 100.0  # base is moved later; the viewBox is cropped to the ink
    xh = glyph_height(LATIN, "x", size)
    ascender = glyph_height(LATIN, "f", size)
    band_mid = base - xh / 2

    # Mark: height set so the loop (radius 28 units) spans 1.55 xh.
    s = 1.55 * xh / 56
    mx, my = 0 - MARK_BOX[0] * s, band_mid - LOOP_CY * s
    mark_right = mx + MARK_BOX[2] * s

    latin, latin_end, _ = shape(LATIN, "masrouf", size, mark_right + 0.5 * xh, base, track=-0.02)
    div_x = latin_end + 0.75 * xh
    ar_size = 70 * xh / glyph_height(ARABIC, "ص", 70)  # ص's tooth = Arabic loop height
    arabic, _, ar_box = shape(ARABIC, "مصروف", ar_size, div_x + 0.75 * xh, base)

    # ar_box is already in SVG coordinates (y down): [1] is its top, [3] its bottom.
    top = min(base - ascender, my + MARK_BOX[1] * s, ar_box[1])
    bottom = max(my + MARK_BOX[3] * s, ar_box[3])
    right = ar_box[2]
    w, h = right, bottom - top

    def svg(ink, rule):
        return (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 {top:.2f} {w:.2f} {h:.2f}" '
            f'width="{w:.0f}" height="{h:.0f}" role="img" aria-label="Masrouf مصروف">\n'
            f'<path fill="{ink}" fill-rule="evenodd" transform="translate({mx:.3f} {my:.3f}) scale({s:.4f})" d="{MARK} {SLOT}"/>\n'
            f'<path fill="{ink}" d="{latin}"/>\n'
            f'<rect x="{div_x - 1:.2f}" y="{band_mid - ascender / 2:.2f}" width="2" height="{ascender:.2f}" rx="1" fill="{rule}"/>\n'
            f'<path fill="{ink}" d="{arabic}"/>\n</svg>\n'
        )

    for name, ink, rule in (("light", "#17121A", "#C9C2CC"), ("dark", "#F4EFF5", "#4A4250")):
        (ROOT / f"assets/brand/masrouf-logo-{name}.svg").write_text(svg(ink, rule), encoding="utf-8", newline="\n")

    # Self-check: Arabic sits on the Latin baseline and matches the x-height.
    assert abs(glyph_height(ARABIC, "ص", ar_size) - xh) < 0.01
    assert mx + MARK_BOX[0] * s == 0 and w > 0 and h > 0
    assert top >= base - ascender - 4, "nothing should rise far above the ascender"
    print(f"ok {w:.0f}x{h:.0f}, xh {xh:.1f}, arabic size {ar_size:.1f}")


if __name__ == "__main__":
    main()
