"""Builds the Back in 249 logo, app icons and splash images.

    python3 tool/brand/build.py                 # writes every icon and logo
    python3 tool/brand/build.py --preview       # only writes a preview sheet
    python3 tool/brand/build.py --site ../Back-in-249-Website/public
                                                # also writes the website's
                                                # logos and favicons

The icon is the Khartoum skyline (drawn by khartoum.py) in the brand colours:
Burj Al-Fateh in front of a gold sun, Al-Nilein Mosque, the University of
Khartoum and the pointed Nile-front tower, above the Tuti bridge, whose deck carries
the Nubian band of painted triangles, and the meeting of the White and Blue
Niles. The colours come from the earlier logo, a painted Nubian doorway,
which is still drawn here (mark()). The words are set in Reem Kufi (SIL Open Font License, fonts/OFL.txt) and
turned into outlines, so the SVGs need no font to display.

Needs Python 3 with fonttools and uharfbuzz (pip install fonttools uharfbuzz)
and Node with Playwright (Chromium) to rasterise the SVG.
"""

import io
import json
import math
import os
import subprocess
import sys
import tempfile

import uharfbuzz as hb
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
FONT_PATH = os.path.join(HERE, "fonts", "ReemKufi.ttf")

# The brand palette. Teal is the painted Nubian door and the app's colour
# since the start; sand and terracotta are the mud walls and the pyramids;
# gold is the sunset; blue is the Nile.
TEAL = "#1E6B63"
TEAL_DARK = "#174F49"
TEAL_LIGHT = "#2E8A7E"
SAND = "#F4E7CF"
TERRACOTTA = "#C4512E"
TERRACOTTA_DARK = "#8E3A20"
GOLD = "#E9A23B"
NILE = "#2C7FA8"
INK = "#13211F"

TAGLINE_AR = "رجّعنا لسودان زمان"

# ---------------------------------------------------------------- lettering

_font = None


def _load_font():
    global _font
    if _font is None:
        tt = TTFont(FONT_PATH)
        bold = instancer.instantiateVariableFont(tt, {"wght": 700})
        buf = io.BytesIO()
        bold.save(buf)
        data = buf.getvalue()
        _font = (TTFont(io.BytesIO(data)), hb.Font(hb.Face(data)))
    return _font


def text_path(text, size, x, y, anchor="start"):
    """The outline of `text` as an SVG path, its baseline at y.

    Returns (d, width). anchor is start, middle or end, like SVG text-anchor.
    """
    tt, hbfont = _load_font()
    upem = tt["head"].unitsPerEm
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    hb.shape(hbfont, buf, {"kern": True, "liga": True})
    width = sum(p.x_advance for p in buf.glyph_positions) * size / upem
    if anchor == "middle":
        x -= width / 2
    elif anchor == "end":
        x -= width
    glyphset = tt.getGlyphSet()
    order = tt.getGlyphOrder()
    pen = SVGPathPen(glyphset)
    s = size / upem
    pen_x = 0
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        gx = x + (pen_x + pos.x_offset) * s
        gy = y - pos.y_offset * s
        glyphset[order[info.codepoint]].draw(
            TransformPen(pen, (s, 0, 0, -s, gx, gy)))
        pen_x += pos.x_advance
    return pen.getCommands(), width


def text_el(text, size, x, y, fill, anchor="start"):
    d, w = text_path(text, size, x, y, anchor)
    return f'<path d="{d}" fill="{fill}"/>', w


# --------------------------------------------------------------------- mark
#
# The Nubian doorway: the logo before the Khartoum skyline, kept so it can
# still be drawn (mark_svg() once used it).
#
# The mark is drawn in a 600 x 760 box: the doorway is 600 wide and 720 tall
# with a round top, standing on a 40-high step.

MARK_W, MARK_H = 600, 760
R_OUT, BAND = 300, 46
CX, CY = 300, 300  # centre of the arch's round top
INNER = (f"M{BAND},720 V{CY} A{R_OUT - BAND},{R_OUT - BAND} 0 0 1 "
         f"{MARK_W - BAND},{CY} V720 Z")


def _band_points(spacing):
    """Points along the middle of the painted band, with the inward normal."""
    r = R_OUT - BAND / 2
    side = 720 - CY
    arc = math.pi * r
    total = 2 * side + arc
    n = int(total // spacing)
    step = total / n
    for i in range(n):
        t = (i + 0.5) * step
        if t < side:  # up the left side
            yield (BAND / 2, 720 - t, 1, 0, 0, -1)
        elif t < side + arc:  # over the top, left to right
            a = math.pi - (t - side) / r
            px, py = CX + r * math.cos(a), CY - r * math.sin(a)
            nx, ny = -math.cos(a), math.sin(a)
            yield (px, py, nx, ny, -ny, nx)
        else:  # down the right side
            yield (MARK_W - BAND / 2, CY + (t - side - arc), -1, 0, 0, 1)


def _triangles(mono=False):
    out = []
    for i, (px, py, nx, ny, tx, ty) in enumerate(_band_points(44)):
        b, h = 30, 26
        # base on the outer side of the band, apex pointing into the doorway
        bx, by = px - nx * h / 2, py - ny * h / 2
        pts = [(bx - tx * b / 2, by - ty * b / 2),
               (bx + tx * b / 2, by + ty * b / 2),
               (px + nx * h / 2, py + ny * h / 2)]
        colour = "#000" if mono else (TERRACOTTA if i % 2 == 0 else TEAL)
        out.append('<polygon points="%s" fill="%s"/>' % (
            " ".join(f"{x:.1f},{y:.1f}" for x, y in pts), colour))
    return "".join(out)


def _pyramid(cx, base_y, width, height, top=14):
    l, r = cx - width / 2, cx + width / 2
    ty = base_y - height
    lit = (f'<polygon points="{l},{base_y} {cx - top / 2},{ty} {cx},{ty} '
           f'{cx},{base_y}" fill="{TERRACOTTA}"/>')
    shade = (f'<polygon points="{cx},{base_y} {cx},{ty} {cx + top / 2},{ty} '
             f'{r},{base_y}" fill="{TERRACOTTA_DARK}"/>')
    return lit + shade


def _palm(x, y, colour):
    trunk = (f'<path d="M{x},{y} C{x + 4},{y - 60} {x - 4},{y - 110} {x - 14},{y - 150}" '
             f'stroke="{colour}" stroke-width="13" fill="none" stroke-linecap="round"/>')
    tx, ty = x - 14, y - 150
    fronds = []
    for dx, dy, cx_, cy_ in [(-70, 20, -40, -30), (-60, -40, -30, -50),
                             (0, -62, -10, -50), (62, -36, 30, -50),
                             (72, 24, 44, -26)]:
        fronds.append(
            f'<path d="M{tx},{ty} Q{tx + cx_},{ty + cy_} {tx + dx},{ty + dy} '
            f'Q{tx + cx_ * 0.6},{ty + cy_ * 0.4 + 8} {tx},{ty} Z" fill="{colour}"/>')
    return trunk + "".join(fronds)


def mark(mono=False):
    """The doorway, in the 600 x 760 mark box. Mono is one flat shape for
    Android's themed (monochrome) icon."""
    outline = (f'M-18,712 V{CY} A{R_OUT + 18},{R_OUT + 18} 0 0 1 '
               f'{MARK_W + 18},{CY} V712 H{MARK_W + 46} V{MARK_H + 4} H-46 V712 Z')
    if mono:
        # the wall solid with the doorway cut out of it, and the sun, the
        # pyramids and the river standing in the doorway
        keep = "".join(_pyramid(cx, 602, w, h).replace(TERRACOTTA_DARK, "#fff")
                       .replace(TERRACOTTA, "#fff")
                       for cx, w, h in ((155, 70, 115), (270, 140, 230), (395, 100, 165)))
        return (f'<mask id="mono" maskUnits="userSpaceOnUse" x="-60" y="-60" width="720" height="900">'
                f'<rect x="-60" y="-60" width="720" height="900" fill="#fff"/>'
                f'<path d="{INNER}" fill="#000"/>'
                f'<circle cx="300" cy="400" r="92" fill="#fff"/>'
                f'<circle cx="300" cy="400" r="78" fill="#000"/>{keep}'
                f'<rect x="40" y="622" width="520" height="100" fill="#fff"/>'
                f'<rect x="-30" y="712" width="660" height="10" fill="#000"/></mask>'
                f'<path d="{outline}" fill="#000" mask="url(#mono)"/>')
    wall = f'<path d="{outline}" fill="{TEAL_DARK}"/>'
    band = (f'<path d="M0,720 V{CY} A{R_OUT},{R_OUT} 0 0 1 {MARK_W},{CY} V720 Z" '
            f'fill="{SAND}"/>')
    scene = f"""
    <defs>
      <clipPath id="door"><path d="{INNER}"/></clipPath>
      <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0" stop-color="#F8D98F"/>
        <stop offset="1" stop-color="#EE9A45"/>
      </linearGradient>
    </defs>
    <g clip-path="url(#door)">
      <rect x="0" y="0" width="{MARK_W}" height="720" fill="url(#sky)"/>
      <circle cx="300" cy="400" r="130" fill="#FFF4DA" opacity="0.35"/>
      <circle cx="300" cy="400" r="92" fill="#FFF4DA"/>
      <path d="M40,560 Q190,515 330,552 T560,535 V720 H40 Z" fill="#EDBE78"/>
      {_pyramid(155, 602, 70, 115)}
      {_pyramid(270, 602, 140, 230)}
      {_pyramid(395, 602, 100, 165)}
      {_palm(500, 612, TEAL_DARK)}
      <rect x="0" y="596" width="{MARK_W}" height="30" fill="#E2B272"/>
      <rect x="0" y="622" width="{MARK_W}" height="100" fill="{NILE}"/>
      <path d="M70,662 q22,-14 44,0 t44,0 t44,0 M300,694 q22,-14 44,0 t44,0 t44,0"
            stroke="#A8DCEB" stroke-width="8" fill="none" stroke-linecap="round"/>
      <g transform="translate(400,612)">
        <path d="M-36,40 H36 L24,56 H-24 Z" fill="{INK}"/>
        <path d="M2,-36 V38 M2,-30 L40,34 H2 Z" fill="#FFFDF6" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/>
      </g>
    </g>"""
    step = (f'<rect x="-30" y="722" width="{MARK_W + 60}" height="30" rx="6" fill="{SAND}"/>')
    return wall + band + _triangles() + scene + step


# The drawing spills out of the mark box: the wall is 18 wider all round the
# arch and the step 46 wider each side. These are the bounds of all of it.
BOX_X, BOX_Y, BOX_W, BOX_H = -46, -18, MARK_W + 92, MARK_H + 22


def mark_group(x, y, height, mono=False):
    """The whole mark, scaled to `height`, its top-left corner at x, y."""
    s = height / BOX_H
    return (f'<g transform="translate({x - BOX_X * s:.2f},{y - BOX_Y * s:.2f}) '
            f'scale({s:.5f})">{mark(mono)}</g>')


# ------------------------------------------------------------------- frames

def svg(w, h, body, bg=None):
    rect = f'<rect width="{w}" height="{h}" fill="{bg}"/>' if bg else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
            f'viewBox="0 0 {w} {h}">{rect}{body}</svg>')


# The icon is the Khartoum skyline as a one-colour silhouette
# (silhouette.py): Al-Nilein Mosque, the Corinthia, the University of
# Khartoum gate, the Nile-front towers and the Tuti bridge, over the Nile
# drawn as wave lines, two rivers meeting. It comes in three looks:
#   light  teal on a sand tile: the app icon, and every logo in light mode
#   tile   ink on a white tile: small logos in dark mode (navbar, footer)
#   bare   sand, no tile: large logos in dark mode (splash, hero)
# Imported here, not at the top, as silhouette.py uses this file's render().

ICON_RADIUS = 0.225  # corner radius of the rounded icon used in the logos
WHITE = "#FFFFFF"
LOOKS = {"light": (TEAL, SAND), "tile": (INK, WHITE), "bare": (SAND, None)}
_uid = [0]


def _sil():
    import silhouette
    return silhouette


def _mark(fg, scale=1.0):
    """The silhouette in the 1024 box, in fg, shrunk by scale about the centre."""
    _uid[0] += 1
    body = _sil().mark_body(fg, uid=f"sil{_uid[0]}")
    if scale != 1:
        body = f'<g transform="translate(512,512) scale({scale}) translate(-512,-512)">{body}</g>'
    return body


def _framed(body, size, scale=1.0):
    """Body (drawn in the 1024 box) scaled into a size x size square."""
    return f'<g transform="scale({size / 1024 * scale:.5f})">{body}</g>'


def icon_group(x, y, size, rounded=True, look="light"):
    """The icon, size x size, top-left at x, y; rounded like a launcher icon."""
    fg, bg = LOOKS[look]
    r = 1024 * ICON_RADIUS if rounded else 0
    tile = f'<rect width="1024" height="1024" rx="{r:.1f}" fill="{bg}"/>' if bg else ""
    return f'<g transform="translate({x:.2f},{y:.2f})">{_framed(tile + _mark(fg), size)}</g>'


def icon_svg(size=1024, scale=1.0, rounded=False):
    """Square app icon on sand (iOS, web, store listing). scale < 1 draws the
    skyline smaller: for maskable web icons, whose launchers crop to a
    central circle."""
    if rounded:
        return svg(size, size, icon_group(0, 0, size))
    return svg(size, size, _framed(_mark(TEAL, scale), size), bg=SAND)


# Android adaptive icons are 108 dp square, of which launchers show about the
# middle 72 dp, cut to their own shape.
ADAPTIVE_SCALE = 0.66


def adaptive_fg_svg(size=1024, mono=False):
    """Android adaptive-icon foreground: the silhouette, teal, or black for
    Android 13's themed icons."""
    return svg(size, size, _framed(_mark("#000" if mono else TEAL, ADAPTIVE_SCALE), size))


def adaptive_bg_svg(size=1024):
    """Android adaptive-icon background: plain sand."""
    return svg(size, size, "", bg=SAND)


def wordmark(x, y, size, dark=False, anchor="start"):
    """'Back in 249', baseline at y, the number in the Sudan flag's colours.
    Returns (svg, width)."""
    ink = SAND if dark else TEAL
    _, w1 = text_path("Back in ", size, 0, 0)
    _, w2 = text_path("249", size, 0, 0)
    total = w1 + w2
    if anchor == "middle":
        x -= total / 2
    a, _ = text_el("Back in ", size, x, y, ink)
    return a + flag_number(x + w1, y, size, dark), total


# The Sudan flag: red, white and black stripes, a green triangle at the hoist.
FLAG_RED, FLAG_WHITE, FLAG_BLACK, FLAG_GREEN = "#D21034", "#FFFFFF", "#000000", "#007229"


def flag_number(x, y, size, dark=False):
    """'249' filled with the Sudan flag, baseline at y, with a thin outline so
    the white stripe shows on light backgrounds and the black on dark ones."""
    d, w = text_path("249", size, x, y)
    top, bottom = y - size * 0.74, y + size * 0.03
    band = (bottom - top) / 3
    outline = SAND if dark else INK
    return (f'<defs><clipPath id="flag249"><path d="{d}"/></clipPath></defs>'
            f'<path d="{d}" fill="none" stroke="{outline}" stroke-width="{size * 0.045:.1f}" '
            f'stroke-linejoin="round"/>'
            f'<g clip-path="url(#flag249)">'
            f'<rect x="{x - 2:.1f}" y="{top:.1f}" width="{w + 4:.1f}" height="{band:.1f}" fill="{FLAG_RED}"/>'
            f'<rect x="{x - 2:.1f}" y="{top + band:.1f}" width="{w + 4:.1f}" height="{band:.1f}" fill="{FLAG_WHITE}"/>'
            f'<rect x="{x - 2:.1f}" y="{top + 2 * band:.1f}" width="{w + 4:.1f}" height="{band + 2:.1f}" fill="{FLAG_BLACK}"/>'
            f'<polygon points="{x - 2:.1f},{top:.1f} {x + w * 0.36:.1f},{(top + bottom) / 2:.1f} '
            f'{x - 2:.1f},{bottom + 2:.1f}" fill="{FLAG_GREEN}"/></g>')


def zigzag(x, y, width, h=14, colours=(TERRACOTTA, GOLD, TEAL)):
    """A strip of painted triangles, like the bands on a Nubian house."""
    n = max(3, int(width // (h * 1.6)))
    step = width / n
    out = []
    for i in range(n):
        x0 = x + i * step
        out.append(f'<polygon points="{x0:.1f},{y + h} {x0 + step / 2:.1f},{y} '
                   f'{x0 + step:.1f},{y + h}" fill="{colours[i % len(colours)]}"/>')
    return "".join(out)


def tagline(x, y, size, dark=False, anchor="middle"):
    return text_el(TAGLINE_AR, size, x, y, GOLD if dark else "#A8661F", anchor)


def stacked_svg(dark=False, w=1000, h=1000, bg=None, look="light"):
    """Icon above the words: splash screen and loading screen. dark: words
    for a dark background."""
    ih = h * 0.50
    body = icon_group((w - ih) / 2, h * 0.04, ih, look=look)
    words, ww = wordmark(w / 2, h * 0.72, h * 0.13, dark, anchor="middle")
    body += words
    body += zigzag(w / 2 - ww / 2, h * 0.765, ww, h=h * 0.022)
    t, _ = tagline(w / 2, h * 0.90, h * 0.085, dark)
    return svg(w, h, body + t, bg)


def horizontal_svg(dark=False, h=200):
    """Icon beside the words: website navbar and headers."""
    mw = h
    gap = h * 0.12
    words, ww = wordmark(mw + gap, h * 0.56, h * 0.42, dark)
    zz = zigzag(mw + gap, h * 0.63, ww, h=h * 0.06)
    t, tw = tagline(mw + gap + ww, h * 0.95, h * 0.24, dark, anchor="end")
    w = mw + gap + max(ww, tw) + 4
    return svg(round(w), h, icon_group(0, 0, h, look="tile" if dark else "light") + words + zz + t)


def mark_svg(h=760, look="light"):
    """The rounded icon alone: in the app, and the website's small logo."""
    return svg(h, h, icon_group(0, 0, h, look=look))


# ------------------------------------------------------------------ render

RENDER_JS = r"""
const { chromium } = require('playwright');
const jobs = JSON.parse(require('fs').readFileSync(process.argv[2], 'utf8'));
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  for (const j of jobs) {
    await page.setViewportSize({ width: j.w, height: j.h });
    await page.setContent(`<html><body style="margin:0;background:transparent">
      <img src="data:image/svg+xml;base64,${Buffer.from(j.svg).toString('base64')}"
           style="display:block;width:${j.w}px;height:${j.h}px"></body></html>`);
    await page.waitForFunction(() => document.images[0].complete);
    await page.screenshot({ path: j.out, omitBackground: true,
                            clip: { x: 0, y: 0, width: j.w, height: j.h } });
  }
  await browser.close();
})();
"""


def render(jobs):
    """jobs: (svg, out_path, width, height)."""
    with tempfile.TemporaryDirectory() as tmp:
        js = os.path.join(tmp, "render.js")
        data = os.path.join(tmp, "jobs.json")
        with open(js, "w") as f:
            f.write(RENDER_JS)
        for _, out, _, _ in jobs:
            os.makedirs(os.path.dirname(out), exist_ok=True)
        with open(data, "w") as f:
            json.dump([{"svg": s, "out": o, "w": w, "h": h} for s, o, w, h in jobs], f)
        env = dict(os.environ, NODE_PATH=subprocess.run(
            ["npm", "root", "-g"], capture_output=True, text=True).stdout.strip())
        subprocess.run(["node", js, data], check=True, env=env)


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)


def _size_of(s):
    import re
    m = re.search(r'width="(\d+)" height="(\d+)"', s)
    return int(m.group(1)), int(m.group(2))


def _rgb_png(src, out, bg):
    """iOS refuses app icons with an alpha channel: flatten onto bg."""
    subprocess.run(["convert", src, "-background", bg, "-alpha", "remove",
                    "-alpha", "off", out], check=True)


def preview(out):
    icon = icon_svg(512)
    rows = [
        (icon, 512, 512),
        (stacked_svg(False, 512, 512, bg="#EEE6D8"), 512, 512),
        (stacked_svg(True, 512, 512, bg="#13211F", look="bare"), 512, 512),
    ]
    d = tempfile.mkdtemp()
    jobs = [(s, os.path.join(d, f"_p{i}.png"), w, h) for i, (s, w, h) in enumerate(rows)]
    hs = horizontal_svg(False, 160)
    jobs.append((hs, os.path.join(d, "_p3.png"), *_size_of(hs)))
    hd = svg(*_size_of(horizontal_svg(True, 160)), horizontal_svg(True, 160).split(">", 1)[1][:-6], bg=INK)
    jobs.append((hd, os.path.join(d, "_p4.png"), *_size_of(hd)))
    small = icon_svg(1024, rounded=True)
    for i, sz in enumerate((48, 96)):
        jobs.append((small, os.path.join(d, f"_s{i}.png"), sz, sz))
    render(jobs)
    subprocess.run(["convert", f"{d}/_p0.png", f"{d}/_p1.png", f"{d}/_p2.png", "+append",
                    "(", f"{d}/_p3.png", "-background", "#F8F6F0", "-gravity", "center",
                    "-extent", "768x200", f"{d}/_p4.png", "-background", INK, "-gravity", "center",
                    "-extent", "768x200", "+append", ")",
                    "(", f"{d}/_s0.png", f"{d}/_s1.png", "-background", "#ffffff", "+append",
                    "-gravity", "west", "-extent", "1536x110", ")",
                    "-background", "#ffffff", "-append", out], check=True)


# ------------------------------------------------------------------ outputs

ANDROID_RES = os.path.join(ROOT, "android", "app", "src", "main", "res")
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
IOS_ICONS = os.path.join(ROOT, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
IOS_LAUNCH = os.path.join(ROOT, "ios", "Runner", "Assets.xcassets", "LaunchImage.imageset")
BRAND_DIR = os.path.join(ROOT, "assets", "brand")
SPLASH_PX = 512  # the splash image is drawn for 4x screens: 128 logical px


def build_app():
    jobs = []
    tmp = tempfile.mkdtemp()

    # Master SVGs, for designers and the store listing
    masters = {
        "logo_mark.svg": mark_svg(),
        "logo_mark_dark.svg": mark_svg(look="tile"),
        "logo_mark_bare.svg": mark_svg(look="bare"),
        "logo_silhouette.svg": _sil().mark_svg(1024, TEAL),
        "logo_stacked_light.svg": stacked_svg(False),
        "logo_stacked_dark.svg": stacked_svg(True, look="bare"),
        "logo_horizontal_light.svg": horizontal_svg(False),
        "logo_horizontal_dark.svg": horizontal_svg(True),
        "app_icon.svg": icon_svg(),
        "android_foreground.svg": adaptive_fg_svg(),
        "android_monochrome.svg": adaptive_fg_svg(mono=True),
    }
    for name, text in masters.items():
        write(os.path.join(BRAND_DIR, name), text)
    jobs.append((icon_svg(), os.path.join(BRAND_DIR, "play_store_icon_512.png"), 512, 512))
    # in the app: the light tile, the white tile for small spots in dark
    # mode, and the bare silhouette for large ones
    for look, name in (("light", "logo_mark"), ("tile", "logo_mark_dark"), ("bare", "logo_mark_bare")):
        jobs.append((mark_svg(look=look), os.path.join(ROOT, "assets", "images", f"{name}.png"), 512, 512))

    # Android launcher icons
    for dens, k in DENSITIES.items():
        d = os.path.join(ANDROID_RES, f"mipmap-{dens}")
        # older Android shows this as it is: give it the rounded corners
        jobs.append((icon_svg(rounded=True), os.path.join(d, "ic_launcher.png"), round(48 * k), round(48 * k)))
        a = round(108 * k)
        jobs.append((adaptive_fg_svg(), os.path.join(d, "ic_launcher_foreground.png"), a, a))
        jobs.append((adaptive_bg_svg(), os.path.join(d, "ic_launcher_background.png"), a, a))
        jobs.append((adaptive_fg_svg(mono=True), os.path.join(d, "ic_launcher_monochrome.png"), a, a))

    # iOS app icons: rendered here, flattened (no alpha) below
    with open(os.path.join(IOS_ICONS, "Contents.json")) as f:
        names = {}
        for img in json.load(f)["images"]:
            pt = float(img["size"].split("x")[0])
            names[img["filename"]] = round(pt * int(img["scale"][0]))
    for name, px in names.items():
        jobs.append((icon_svg(), os.path.join(tmp, name), px, px))

    # Splash images: light over the sand wallpaper, dark over the night one
    light, dark = stacked_svg(False), stacked_svg(True, look="bare")
    jobs.append((light, os.path.join(ROOT, "assets", "images", "splash.png"), SPLASH_PX, SPLASH_PX))
    jobs.append((dark, os.path.join(ROOT, "assets", "images", "splash_dark.png"), SPLASH_PX, SPLASH_PX))
    for dens, k in DENSITIES.items():
        px = round(SPLASH_PX * k / 4)
        jobs.append((light, os.path.join(ANDROID_RES, f"drawable-{dens}", "splash.png"), px, px))
        jobs.append((dark, os.path.join(ANDROID_RES, f"drawable-night-{dens}", "splash.png"), px, px))
    for suffix, k in (("", 1), ("@2x", 2), ("@3x", 3)):
        px = round(SPLASH_PX * k / 4)
        jobs.append((light, os.path.join(IOS_LAUNCH, f"LaunchImage{suffix}.png"), px, px))
        jobs.append((dark, os.path.join(IOS_LAUNCH, f"LaunchImageDark{suffix}.png"), px, px))

    # Flutter web
    web = os.path.join(ROOT, "web")
    for px in (192, 512):
        jobs.append((icon_svg(), os.path.join(web, "icons", f"Icon-{px}.png"), px, px))
        jobs.append((icon_svg(scale=0.8), os.path.join(web, "icons", f"Icon-maskable-{px}.png"), px, px))
    jobs.append((icon_svg(), os.path.join(web, "icons", "apple-touch-icon.png"), 180, 180))
    jobs.append((icon_svg(), os.path.join(web, "favicon.png"), 32, 32))
    for k in (1, 2, 3, 4):
        px = round(SPLASH_PX * k / 4)
        jobs.append((light, os.path.join(web, "splash", "img", f"light-{k}x.png"), px, px))
        jobs.append((dark, os.path.join(web, "splash", "img", f"dark-{k}x.png"), px, px))
    for px in (16, 32, 48):
        jobs.append((icon_svg(), os.path.join(tmp, f"fav{px}.png"), px, px))

    render(jobs)

    for name in names:
        _rgb_png(os.path.join(tmp, name), os.path.join(IOS_ICONS, name), SAND)
    subprocess.run(["convert"] + [os.path.join(tmp, f"fav{px}.png") for px in (16, 32, 48)]
                   + [os.path.join(web, "icons", "favicon.ico")], check=True)
    _write_ios_launch_contents()


def _write_ios_launch_contents():
    images = []
    for dark in (False, True):
        for suffix, scale in (("", "1x"), ("@2x", "2x"), ("@3x", "3x")):
            img = {"filename": f"LaunchImage{'Dark' if dark else ''}{suffix}.png",
                   "idiom": "universal", "scale": scale}
            if dark:
                img["appearances"] = [{"appearance": "luminosity", "value": "dark"}]
            images.append(img)
    write(os.path.join(IOS_LAUNCH, "Contents.json"), json.dumps(
        {"images": images, "info": {"author": "xcode", "version": 1}}, indent=2) + "\n")


def og_svg(w=1200, h=630):
    """The link-preview card: the icon and the words on the sand wall, with
    a painted band top and bottom."""
    body = zigzag(0, 0, w, h=22, colours=(TERRACOTTA, GOLD, TEAL))
    body += zigzag(0, h - 22, w, h=22, colours=(TEAL, GOLD, TERRACOTTA))
    ih = h * 0.66
    body += icon_group(90, (h - ih) / 2, ih)
    x = 90 + ih + 70
    words, ww = wordmark(x, h * 0.47, 104)
    body += words + zigzag(x, h * 0.53, ww, h=18)
    t, _ = tagline(x + ww, h * 0.72, 64, anchor="end")
    return svg(w, h, body + t, bg="#EEE6D8")


def build_site(public):
    img = os.path.join(public, "images")
    for name, text in {
        # light mode
        "logo-mark.svg": mark_svg(),
        "logo-horizontal.svg": horizontal_svg(False),
        "logo-stacked.svg": stacked_svg(False),
        "logo-stacked-dark.svg": stacked_svg(True),       # light tile, words for the photo
        # dark mode: the white tile when small, the bare skyline when large
        "logo-mark-dark.svg": mark_svg(look="tile"),
        "logo-mark-bare.svg": mark_svg(look="bare"),
        "logo-horizontal-dark.svg": horizontal_svg(True),
        "logo-stacked-dark-bare.svg": stacked_svg(True, look="bare"),
    }.items():
        write(os.path.join(img, name), text)
    tmp = tempfile.mkdtemp()
    jobs = [
        (stacked_svg(False), os.path.join(img, "back-in-249-high-resolution-logo-transparent.png"), 1000, 1000),
        (icon_svg(), os.path.join(public, "android-chrome-192x192.png"), 192, 192),
        (icon_svg(), os.path.join(public, "android-chrome-512x512.png"), 512, 512),
        (icon_svg(), os.path.join(public, "apple-touch-icon.png"), 180, 180),
        (icon_svg(), os.path.join(public, "favicon-16x16.png"), 16, 16),
        (icon_svg(), os.path.join(public, "favicon-32x32.png"), 32, 32),
        (icon_svg(), os.path.join(tmp, "fav48.png"), 48, 48),
        (og_svg(), os.path.join(tmp, "og.png"), 1200, 630),
    ]
    render(jobs)
    subprocess.run(["convert", os.path.join(public, "favicon-16x16.png"),
                    os.path.join(public, "favicon-32x32.png"), os.path.join(tmp, "fav48.png"),
                    os.path.join(public, "favicon.ico")], check=True)
    for name in ("og-image.jpg", "twitter-image.jpg"):
        subprocess.run(["convert", os.path.join(tmp, "og.png"), "-quality", "88",
                        os.path.join(img, name)], check=True)


def main():
    args = sys.argv[1:]
    if "--preview" in args:
        out = os.path.abspath(args[args.index("--preview") + 1]) if len(args) > 1 else "/tmp/brand_preview.png"
        preview(out)
        print(out)
        return
    build_app()
    if "--site" in args:
        build_site(os.path.abspath(args[args.index("--site") + 1]))


if __name__ == "__main__":
    main()
