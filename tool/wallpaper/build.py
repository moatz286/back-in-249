"""Builds the posts-feed wallpaper tiles from doodles.py.

    python3 tool/wallpaper/build.py            # writes the PNG tiles
    python3 tool/wallpaper/build.py --sheet    # also writes a labelled contact sheet

After changing the art, also regenerate the native splash screens, whose
background is the top of the wallpaper (assets/splash/):

    dart run flutter_native_splash:create

then move the Android background out of the density-scaled folders, or
Android blows it up about 3x on sharp screens (over 100 MB) at launch:

    cd android/app/src/main/res
    mkdir -p drawable-nodpi drawable-night-nodpi
    mv drawable/background.png drawable-nodpi/
    mv drawable-night/background.png drawable-night-nodpi/
    rm -f drawable-v21/background.png drawable-night-v21/background.png

Needs Python 3 and Node with Playwright (Chromium) to rasterise the SVG.

The tile is 5 doodles across and 42 down, one doodle per cell, so all 210
appear once per tile. It is 400 x 3360 logical pixels (rendered at 2x), about
one phone wide, and repeats seamlessly in both directions. It is saved as two
halves, sudan_wallpaper_<theme>_1.png and _2.png (800 x 3360 px each), so no
single image is taller than older phones' GPUs can hold; the app stacks them
1, 2, 1, 2, ... The wallpaper drifts slowly behind the content, so every
doodle comes into view.
"""

import json
import math
import os
import random
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from doodles import DOODLES  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT_DIR = os.path.join(ROOT, "assets", "images")

COLS = 5
ROWS = -(-len(DOODLES) // COLS)  # 42 rows for 210 doodles
PARTS = 2          # the tile is saved as this many horizontal strips
SPLASH_SCALE = 3   # the native splash background is drawn at 3x
SPLASH_HEIGHT = 867  # 400 wide by 867 tall: the shape of a modern phone (430 x 932)
SPLASH_DIR = os.path.join(ROOT, "assets", "splash")
CELL = 80          # logical pixels per cell
SCALE = 2          # PNG pixels per logical pixel
STROKE = 3.2       # in the doodles' 100-unit box

THEMES = {
    # name: (background, doodle stroke)
    "light": ("#EEE6D8", "#DBCDB4"),
    "dark": ("#13211F", "#22403A"),
}


def doodle_group(svg, x, y, size, angle, color):
    s = size / 100.0
    return (
        f'<g transform="translate({x:.1f} {y:.1f}) rotate({angle:.1f}) '
        f'scale({s:.3f}) translate(-50 -50)" stroke="{color}" fill="none" '
        f'stroke-width="{STROKE}" stroke-linecap="round" stroke-linejoin="round">'
        f"{svg}</g>"
    )


def filler(rng, x, y, color):
    """A small mark between doodles: dot, ring, plus or sparkle."""
    kind = rng.choice(["dot", "ring", "plus", "spark"])
    if kind == "dot":
        return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="1.6" fill="{color}"/>'
    if kind == "ring":
        return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="2.6" fill="none" stroke="{color}" stroke-width="1.4"/>'
    if kind == "plus":
        return (f'<path d="M{x-3:.1f} {y:.1f}H{x+3:.1f}M{x:.1f} {y-3:.1f}V{y+3:.1f}" '
                f'stroke="{color}" stroke-width="1.4" stroke-linecap="round"/>')
    return (f'<path d="M{x:.1f} {y-4:.1f}Q{x:.1f} {y:.1f} {x+4:.1f} {y:.1f}Q{x:.1f} {y:.1f} {x:.1f} {y+4:.1f}'
            f'Q{x:.1f} {y:.1f} {x-4:.1f} {y:.1f}Q{x:.1f} {y:.1f} {x:.1f} {y-4:.1f}Z" fill="{color}"/>')


def layout():
    """Fixed, shuffled placement so neighbouring doodles differ in kind."""
    rng = random.Random(249)
    items = list(DOODLES)
    assert len(items) == COLS * ROWS, f"need a multiple of {COLS} doodles, have {len(items)}"
    # Deal categories round-robin so two buildings rarely sit side by side.
    by_cat = {}
    for d in items:
        by_cat.setdefault(d[3], []).append(d)
    for lst in by_cat.values():
        rng.shuffle(lst)
    order = []
    cats = sorted(by_cat, key=lambda c: -len(by_cat[c]))
    while any(by_cat.values()):
        for c in cats:
            if by_cat[c]:
                order.append(by_cat[c].pop())
    placed = []
    for i, d in enumerate(order):
        row, col = divmod(i, COLS)
        # Shift every other row by half a cell for a scattered look; the
        # shifted doodle that would hang over the right edge wraps instead.
        shift = CELL / 2 if row % 2 else 0
        cx = (col * CELL + CELL / 2 + shift) % (COLS * CELL)
        cy = row * CELL + CELL / 2
        cx += rng.uniform(-5, 5)
        cy += rng.uniform(-5, 5)
        size = rng.uniform(62, 68)
        angle = rng.uniform(-16, 16)
        placed.append((d, cx, cy, size, angle))
    return placed


def tile_svg(theme):
    bg, ink = THEMES[theme]
    w, h = COLS * CELL, ROWS * CELL
    rng = random.Random(1956)
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">',
             f'<rect width="{w}" height="{h}" fill="{bg}"/>',
             f'<style>{FONT_CSS}.f{{fill:{ink};stroke:none}}</style>']
    for d, cx, cy, size, angle in layout():
        # A doodle near the left/right edge is drawn a second time one tile
        # over, so the wrap is seamless.
        for dx in (-w, 0, w):
            x = cx + dx
            if -size < x < w + size:
                parts.append(doodle_group(d[5], x, cy, size, angle, ink))
    # Fillers sit on the cell corners, between the doodles.
    for row in range(ROWS):
        for col in range(COLS):
            x = col * CELL + rng.uniform(-4, 4) + (CELL / 2 if row % 2 == 0 else 0)
            y = row * CELL + rng.uniform(-4, 4)
            if 4 < y < h - 4:
                x %= w
                parts.append(filler(rng, x, y, ink))
    parts.append("</svg>")
    return "".join(parts)


def sheet_html():
    cells = []
    for i, d in enumerate(DOODLES, 1):
        svg = (f'<svg viewBox="0 0 100 100" width="110" height="110" fill="none" stroke="#3a3a3a" '
               f'stroke-width="{STROKE}" stroke-linecap="round" stroke-linejoin="round">'
               f'<style>{FONT_CSS}.f{{fill:#3a3a3a;stroke:none}}</style>{d[5]}</svg>')
        cells.append(f'<div class="c">{svg}<div class="n">{i}. {d[0]}</div></div>')
    return ('<html><body style="margin:0;background:#f4efe6;font:11px sans-serif">'
            '<style>.g{display:grid;grid-template-columns:repeat(10,130px);gap:6px;padding:10px}'
            '.c{background:#fff;border-radius:8px;text-align:center;padding:6px 2px}'
            '.n{height:28px;overflow:hidden}</style>'
            f'<div class="g">{"".join(cells)}</div></body></html>')


FONT = os.path.join(HERE, "fonts", "NotoKufiArabic-Bold.woff2")
FONT_CSS = (f"@font-face{{font-family:Kufi;src:url(file://{FONT}) format('woff2')}}"
            ".ar{font-family:Kufi;font-weight:700}")


RENDER_JS = r"""
const { chromium } = require('playwright');
const jobs = JSON.parse(process.argv[2]);
(async () => {
  const browser = await chromium.launch();
  for (const j of jobs) {
    const page = await browser.newPage({ viewport: { width: j.w, height: j.h }, deviceScaleFactor: j.scale });
    await page.goto('file://' + j.src);
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: j.out, fullPage: true, omitBackground: false });
    await page.close();
  }
  await browser.close();
})();
"""


def render(jobs):
    with tempfile.TemporaryDirectory() as tmp:
        js = os.path.join(tmp, "render.js")
        with open(js, "w") as f:
            f.write(RENDER_JS)
        subprocess.run(["node", js, json.dumps(jobs)], check=True)


CATALOG_INTRO = """# The Sudan doodle wallpaper

The app sits on a wallpaper of 210 line drawings from across Sudan: ancient
and modern landmarks, people who shaped the country, everyday customs and
traditions, food, crafts and nature, and the events that marked its history,
from Karari in 1898 to the December Revolution of 2018-2019, and a section
in memory of those Sudan has lost: we will not forget (لن ننسى).

It appears behind the posts feed, a single post, the loading screens and the
sign-in page. It is one seamless tile that drifts slowly behind the content
(with the scroll on the feed, on its own on the loading screen), so every
doodle comes into view.

People are drawn as the thing each is best known for, not as faces, because
a face cannot be recognised at doodle size. Present-day political and military
figures are left out on purpose.

Regenerate the tiles and this page with `python3 tool/wallpaper/build.py`
after editing `tool/wallpaper/doodles.py`.
"""

CATALOG_SOURCES = """
## Sources

- UNESCO World Heritage sites in Sudan (Meroe, Jebel Barkal and the Napatan
  sites, Kerma, Suakin, Sanganeb and Dungonab, Jebel Marra): https://en.wikipedia.org/wiki/List_of_World_Heritage_Sites_in_Sudan
- Nubian pyramids and Nuri: https://en.wikipedia.org/wiki/Nubian_pyramids, https://en.wikipedia.org/wiki/Nuri
- Khalifa House, Republican Palace, Gordon Memorial College: https://en.wikipedia.org/wiki/Khalifa_House_Museum,
  https://en.wikipedia.org/wiki/Republican_Palace,_Khartoum, https://sudan.un.org/sites/default/files/2019-10/180520_WH%20sites%20Final%20en_0.pdf
- Faras and Old Dongola: https://en.wikipedia.org/wiki/Faras, https://en.wikipedia.org/wiki/Old_Dongola
- Jirtig (UNESCO urgent-safeguarding list, 2025) and weddings: https://en.wikipedia.org/wiki/Jirtig, https://en.wikipedia.org/wiki/Marriage_in_Sudan
- Hamed al-Nil dhikr: https://www.atlasobscura.com/places/sheikh-hamadal-nil-tomb
- Nuba wrestling: https://en.wikipedia.org/wiki/Nuba_wrestling
- Food: https://en.wikipedia.org/wiki/Sudanese_cuisine, https://en.wikipedia.org/wiki/Kisra
- Crafts (tabaq, jabana, Nubian silver): https://visitsudan.org/en/heritage.html
- Emblem (secretary bird) and gum arabic: https://en.wikipedia.org/wiki/Emblem_of_Sudan, https://en.wikipedia.org/wiki/Wildlife_of_Sudan
- Music: https://en.wikipedia.org/wiki/Mohammed_Wardi, https://en.wikipedia.org/wiki/Music_of_Sudan,
  https://en.wikipedia.org/wiki/Hawa_Al-Tagtaga, https://en.wikipedia.org/wiki/Aisha_Musa_Ahmad, https://en.wikipedia.org/wiki/Khalil_Farah
- Art: https://en.wikipedia.org/wiki/Kamala_Ibrahim_Ishaq, https://en.wikipedia.org/wiki/Ahmed_Shibrain
- History: https://en.wikipedia.org/wiki/Amanirenas, https://en.wikipedia.org/wiki/Ali_Dinar,
  https://en.wikipedia.org/wiki/Ali_Abd_al_Latif, https://en.wikipedia.org/wiki/Ismail_al-Azhari,
  https://en.wikipedia.org/wiki/Fatima_Ahmed_Ibrahim
- Sport: https://en.wikipedia.org/wiki/Ismail_Ahmed_Ismail
- Events: https://en.wikipedia.org/wiki/Sudanese_revolution (December 2018 in Atbara, the April 2019
  sit-in, the slogans), https://en.wikipedia.org/wiki/1985_Sudanese_Revolution,
  https://en.wikipedia.org/wiki/October_1964_Revolution_(Sudan), https://en.wikipedia.org/wiki/1970_African_Cup_of_Nations,
  https://en.wikipedia.org/wiki/Battle_of_Omdurman
- In memory: https://en.wikipedia.org/wiki/Khartoum_massacre (3 June 2019),
  https://en.wikipedia.org/wiki/2013_Sudanese_protests, https://en.wikipedia.org/wiki/War_in_Darfur,
  https://en.wikipedia.org/wiki/Wadi_Halfa (the old town under Lake Nubia), https://en.wikipedia.org/wiki/South_Sudan,
  https://en.wikipedia.org/wiki/Sudanese_civil_war_(2023%E2%80%93present), https://en.wikipedia.org/wiki/Emergency_Response_Rooms
- Arabic lettering: Noto Kufi Arabic (SIL Open Font License, see tool/wallpaper/fonts/OFL.txt)
"""


def write_catalog():
    lines = [CATALOG_INTRO]
    cats = []
    for d in DOODLES:
        if d[3] not in cats:
            cats.append(d[3])
    n = 0
    for cat in cats:
        lines.append(f"\n## {cat}\n")
        lines.append("| # | Doodle | بالعربي | Region |")
        lines.append("|---|---|---|---|")
        for d in DOODLES:
            if d[3] == cat:
                n += 1
                lines.append(f"| {n} | {d[1]} | {d[2]} | {d[4]} |")
    lines.append(CATALOG_SOURCES)
    path = os.path.join(ROOT, "docs", "sudan-doodle-wallpaper.md")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write("\n".join(lines))
    print("wrote", path)


def main():
    from PIL import Image

    write_catalog()
    tmp = tempfile.mkdtemp()
    jobs = []
    w, h = COLS * CELL, ROWS * CELL
    assert ROWS % PARTS == 0
    for theme in THEMES:
        src = os.path.join(tmp, f"tile_{theme}.html")
        with open(src, "w") as f:
            f.write('<html><body style="margin:0">' + tile_svg(theme) + "</body></html>")
        jobs.append({"src": src, "out": os.path.join(tmp, f"tile_{theme}.png"),
                     "w": w, "h": h, "scale": SCALE, "theme": theme})
        jobs.append({"src": src, "out": os.path.join(tmp, f"splash_{theme}.png"),
                     "w": w, "h": h, "scale": SPLASH_SCALE, "splash": theme})
    if "--sheet" in sys.argv:
        src = os.path.join(tmp, "sheet.html")
        with open(src, "w") as f:
            f.write(sheet_html())
        out = sys.argv[sys.argv.index("--sheet") + 1] if len(sys.argv) > sys.argv.index("--sheet") + 1 \
            else os.path.join(tmp, "sheet.png")
        jobs.append({"src": src, "out": out, "w": 1380, "h": 800, "scale": 1})
        print("wrote contact sheet", out)
    render(jobs)
    for j in jobs:
        if "splash" in j:
            # The native splash background: the top of the tile, phone-shaped,
            # so the splash flows straight into the loading screen, which
            # starts at the same spot. Not bundled as a Flutter asset;
            # flutter_native_splash copies it into the Android and iOS projects.
            tile = Image.open(j["out"]).convert("RGB")
            out = os.path.join(SPLASH_DIR, f"background_{j['splash']}.png")
            os.makedirs(SPLASH_DIR, exist_ok=True)
            tile.crop((0, 0, tile.width, round(SPLASH_HEIGHT * SPLASH_SCALE))).save(out, optimize=True)
            print("wrote", out)
        if "theme" not in j:
            continue
        tile = Image.open(j["out"]).convert("RGB")
        strip = tile.height // PARTS
        for i in range(PARTS):
            out = os.path.join(OUT_DIR, f"sudan_wallpaper_{j['theme']}_{i + 1}.png")
            tile.crop((0, i * strip, tile.width, (i + 1) * strip)).save(out, optimize=True)
            print("wrote", out)

if __name__ == "__main__":
    main()
