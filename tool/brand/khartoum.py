"""The Khartoum skyline app icon: an alternative to the Nubian doorway.

    python3 tool/brand/khartoum.py --preview OUT.png         # blue and gold
    python3 tool/brand/khartoum.py --preview OUT.png --mix   # in the doorway logo's colours

Flat, geometric and without text: the Corinthia hotel (Burj Al-Fateh, the
'egg') in front of a gold sun, Al-Nilein Mosque to its left, the University
of Khartoum and the pointed Nile-front tower to its right, the Tuti suspension bridge
across the front, and below it the meeting of the
pale White Nile and the deep Blue Nile at Al-Mogran.

Drawn on a 1024 canvas. Everything important sits inside the central circle
Android keeps for adaptive icons (about 66% of the width).
"""

import math
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from build import render, svg  # noqa: E402

NIGHT = "#0E2A47"       # the sky at the top
DUSK = "#1D5C8E"        # the sky at the horizon
SKYLINE = "#0A1F35"     # buildings
GOLD = "#F2B544"
GOLD_LIGHT = "#FFD98A"
BLUE_NILE = "#1A5FA6"
WHITE_NILE = "#B9D7E8"
# The same scene in the doorway logo's colours ('the mix'): teal sky, sand
# and Nile blue rivers, and the Nubian painted band along the bridge deck.
MIX = dict(NIGHT="#174F49", DUSK="#2E8A7E", SKYLINE="#13211F", GOLD="#E9A23B",
           GOLD_LIGHT="#FFE3A8", BLUE_NILE="#2C7FA8", WHITE_NILE="#D3E6E1")
_mix = False


def use_mix():
    """Switch every later drawing to the mix palette."""
    global _mix
    globals().update(MIX)
    _mix = True


HORIZON = 640           # where the buildings stand
DECK = 700              # the bridge deck


def _sky(ext=0):
    return f"""
    <defs>
      <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0" stop-color="{NIGHT}"/>
        <stop offset="1" stop-color="{DUSK}"/>
      </linearGradient>
      <radialGradient id="sun" cx="0.5" cy="0.5" r="0.5">
        <stop offset="0" stop-color="{GOLD_LIGHT}"/>
        <stop offset="1" stop-color="{GOLD}"/>
      </radialGradient>
    </defs>
    <rect x="{-ext}" y="{-ext}" width="{1024 + 2 * ext}" height="{1024 + 2 * ext}" fill="url(#sky)"/>"""


def _sun():
    return f'<circle cx="512" cy="{HORIZON - 110}" r="196" fill="url(#sun)"/>'


def _rivers(ext=0):
    """The White Nile from the left, the Blue Nile from the right, meeting
    in the middle and running on north as one. ext carries them on past the
    edges of the 1024 square, for Android's oversized icon layers."""
    lean = ext * 0.15  # the rivers keep their slant past the bottom edge
    return f"""
    <rect x="{-ext}" y="{HORIZON}" width="{1024 + 2 * ext}" height="{1024 - HORIZON + ext}" fill="{BLUE_NILE}"/>
    <path d="M{-ext},{HORIZON} H470 C450,780 330,900 300,1024 L{300 - lean},{1024 + ext} H{-ext} Z"
          fill="{WHITE_NILE}"/>
    <path d="M300,1024 C330,900 450,780 470,{HORIZON} H512 C500,790 420,920 400,1024
             L{400 - lean},{1024 + ext} H{300 - lean} Z"
          fill="{"#86B9C6" if _mix else "#6FA6CF"}"/>
    <g stroke="{GOLD}" stroke-width="10" stroke-linecap="round" opacity="0.9">
      <line x1="452" y1="772" x2="572" y2="772"/>
      <line x1="472" y1="810" x2="552" y2="810"/>
      <line x1="492" y1="846" x2="532" y2="846"/>
    </g>"""


def _corinthia(cx=512, base=HORIZON, h=320, w=210):
    """Burj Al-Fateh: an egg cut flat at the bottom, banded with windows."""
    top = base - h
    # widest a third of the way up, blunt at the top, cut off at the ground
    egg = (f"M{cx - w * 0.36},{base} "
           f"C{cx - w * 0.56},{base - h * 0.30} {cx - w * 0.50},{top} {cx},{top} "
           f"C{cx + w * 0.50},{top} {cx + w * 0.56},{base - h * 0.30} {cx + w * 0.36},{base} Z")
    bands = "".join(
        f'<line x1="{cx - w}" y1="{top + h * t:.0f}" x2="{cx + w}" y2="{top + h * t:.0f}"/>'
        for t in (0.16, 0.30, 0.44, 0.58, 0.72, 0.86))
    return (f'<defs><clipPath id="egg"><path d="{egg}"/></clipPath></defs>'
            f'<path d="{egg}" fill="{SKYLINE}"/>'
            f'<g clip-path="url(#egg)" stroke="{GOLD}" stroke-width="7" opacity="0.85">{bands}</g>')


def _nilein(cx=318, base=HORIZON):
    """Al-Nilein Mosque at the confluence: a low ribbed shell of a dome on a
    plinth, with one slim minaret beside it."""
    plinth = base - 26
    # a low, wide shell, not a tall dome
    shell = (f"M{cx - 104},{plinth} C{cx - 100},{plinth - 70} {cx - 60},{plinth - 98} {cx},{plinth - 100} "
             f"C{cx + 60},{plinth - 98} {cx + 100},{plinth - 70} {cx + 104},{plinth} Z")
    top = plinth - 100
    ribs = "".join(
        f'<path d="M{cx},{top} Q{cx + d * 0.55},{top + 40} {cx + d},{plinth}"/>'
        for d in (-74, -38, 0, 38, 74))
    mx, mh = cx - 140, 250
    minaret = (f'<rect x="{mx - 8}" y="{base - mh}" width="16" height="{mh}" fill="{SKYLINE}"/>'
               f'<rect x="{mx - 14}" y="{base - mh * 0.78}" width="28" height="9" fill="{SKYLINE}"/>'
               f'<polygon points="{mx - 10},{base - mh} {mx + 10},{base - mh} {mx},{base - mh - 40}" fill="{SKYLINE}"/>')
    return (f'<rect x="{cx - 114}" y="{plinth}" width="228" height="26" fill="{SKYLINE}"/>'
            f'<path d="{shell}" fill="{SKYLINE}"/>'
            f'<g stroke="{GOLD}" stroke-width="5" fill="none" opacity="0.75">{ribs}</g>'
            + minaret)


def _university(cx=662, base=HORIZON):
    """University of Khartoum (Gordon Memorial College): a crenellated gate
    tower between two arcaded wings."""
    th, tw = 190, 46
    tower = (f'<rect x="{cx - tw / 2}" y="{base - th}" width="{tw}" height="{th}" fill="{SKYLINE}"/>'
             + "".join(f'<rect x="{cx - tw / 2 + k * 17}" y="{base - th - 12}" width="12" height="12" fill="{SKYLINE}"/>'
                       for k in range(3))
             + f'<circle cx="{cx}" cy="{base - th + 40}" r="10" fill="{GOLD}"/>'
             + f'<path d="M{cx - 9},{base} V{base - 40} A9,9 0 0 1 {cx + 9},{base - 40} V{base} Z" fill="{GOLD}" opacity="0.85"/>')
    wings = ""
    for x0 in (cx - tw / 2 - 74, cx + tw / 2):
        wings += f'<rect x="{x0}" y="{base - 92}" width="74" height="92" fill="{SKYLINE}"/>'
        for k in range(3):
            ax = x0 + 14 + k * 23
            wings += (f'<path d="M{ax - 7},{base - 14} V{base - 44} A7,7 0 0 1 {ax + 7},{base - 44} '
                      f'V{base - 14} Z" fill="{GOLD}" opacity="0.7"/>')
    return wings + tower


def _nile_tower(cx=800, base=HORIZON):
    """The pointed tower on the Nile front: a glass body for its lower half,
    then an open frame of two curved ribs, rungs and a central spine rising
    to a point."""
    h = 330
    top = base - h
    outline = (f"M{cx - 30},{base} C{cx - 40},{base - h * 0.45} {cx - 24},{base - h * 0.82} {cx},{top} "
               f"C{cx + 24},{base - h * 0.82} {cx + 40},{base - h * 0.45} {cx + 30},{base} Z")
    glass_top = base - h * 0.56
    rungs = "".join(f'<line x1="{cx - 40}" y1="{y:.0f}" x2="{cx + 40}" y2="{y:.0f}"/>'
                    for y in (glass_top - 26, glass_top - 54, glass_top - 82, glass_top - 108))
    return (f'<defs><clipPath id="ntower"><path d="{outline}"/></clipPath></defs>'
            # the glass body: the lower part of the shape, solid
            f'<g clip-path="url(#ntower)">'
            f'<rect x="{cx - 44}" y="{glass_top:.0f}" width="88" height="{base - glass_top:.0f}" fill="{SKYLINE}"/>'
            f'<g stroke="{SKYLINE}" stroke-width="6">{rungs}</g></g>'
            # the open frame: the two ribs and the spine
            f'<path d="{outline}" fill="none" stroke="{SKYLINE}" stroke-width="9" stroke-linejoin="round"/>'
            f'<line x1="{cx}" y1="{top - 6}" x2="{cx}" y2="{base}" stroke="{SKYLINE}" stroke-width="6"/>'
            f'<circle cx="{cx}" cy="{top - 2}" r="6" fill="{SKYLINE}"/>'
            # the glass, banded in gold like the egg
            f'<g clip-path="url(#ntower)" stroke="{GOLD}" stroke-width="4" opacity="0.7">'
            + "".join(f'<line x1="{cx - 44}" y1="{y:.0f}" x2="{cx + 44}" y2="{y:.0f}"/>'
                      for y in (glass_top + 24, glass_top + 52, glass_top + 80, glass_top + 108))
            + f'<line x1="{cx}" y1="{glass_top:.0f}" x2="{cx}" y2="{base}" stroke-width="3"/></g>')


def _city():
    """A few low blocks, so the landmarks read as a city."""
    blocks = [(120, 54, 44), (424, 70, 30)]
    return "".join(f'<rect x="{x}" y="{HORIZON - h}" width="{w}" height="{h}" fill="{SKYLINE}"/>'
                   for x, h, w in blocks)


def _deck(ext=0):
    if not _mix:
        return f'<rect x="{-ext}" y="{DECK}" width="{1024 + 2 * ext}" height="20" fill="{GOLD}"/>'
    # the Nubian band: terracotta, gold and sand triangles on a dark deck
    cols, st = ("#C4512E", "#E9A23B", "#F4E7CF"), 32
    first, last = -math.ceil(ext / st), math.ceil((1024 + ext) / st)
    return (f'<rect x="{-ext}" y="{DECK}" width="{1024 + 2 * ext}" height="24" fill="#13211F"/>'
            + "".join(f'<polygon points="{i * st:.1f},{DECK + 24} {i * st + st / 2:.1f},{DECK + 2} '
                      f'{(i + 1) * st:.1f},{DECK + 24}" fill="{cols[i % 3]}"/>'
                      for i in range(first, last)))


def _bridge(ext=0):
    """The Tuti suspension bridge: two gate-shaped pylons, the main cable
    sagging between them, hangers down to the deck."""
    left, right, top = 150, 874, 548
    sag = DECK - 26
    cable = (f"M-20,{DECK - 6} Q{left - 100},{top + 70} {left},{top} "
             f"Q512,{sag + (sag - top)} {right},{top} "
             f"Q{right + 100},{top + 70} 1044,{DECK - 6}")
    hangers = []
    for i in range(1, 16):
        x = left + (right - left) * i / 16
        t = i / 16
        y = (1 - t) ** 2 * top + 2 * (1 - t) * t * (sag + (sag - top)) + t ** 2 * top
        hangers.append(f'<line x1="{x:.0f}" y1="{y:.0f}" x2="{x:.0f}" y2="{DECK}"/>')

    def pylon(x):
        return (f'<path d="M{x - 26},{DECK + 30} V{top + 6} Q{x - 26},{top - 14} {x - 12},{top - 14} '
                f'H{x + 12} Q{x + 26},{top - 14} {x + 26},{top + 6} V{DECK + 30} '
                f'H{x + 12} V{top + 30} H{x - 12} V{DECK + 30} Z" fill="{GOLD}"/>')
    return (f'<g stroke="{GOLD}" stroke-width="5" opacity="0.9">{"".join(hangers)}</g>'
            f'<path d="{cable}" stroke="{GOLD}" stroke-width="12" fill="none" stroke-linecap="round"/>'
            + _deck(ext)
            + f'<rect x="{-ext}" y="{DECK + 20}" width="{1024 + 2 * ext}" height="8" fill="{SKYLINE}" opacity="0.35"/>'
            + pylon(left) + pylon(right))


def layers(ext=0):
    """The scene as two layers, in the 1024 box: behind (sky, sun, rivers)
    and in front (the skyline and the bridge). ext draws the sky, rivers and
    deck that far past every edge."""
    # the skyline is drawn a little larger than life, around its foot, so
    # the landmarks still read at launcher size
    grow = f"translate(512,{HORIZON}) scale(1.2) translate(-512,-{HORIZON})"

    def above_water(cid, body):
        return (f'<defs><clipPath id="{cid}"><rect x="{-ext}" y="{-ext}" width="{1024 + 2 * ext}" '
                f'height="{HORIZON + ext}"/></clipPath></defs>'
                f'<g clip-path="url(#{cid})"><g transform="{grow}">{body}</g></g>')
    back = _sky(ext) + _rivers(ext) + above_water("sunclip", _sun())
    front = (above_water("land", _city() + _nilein() + _university() + _nile_tower() + _corinthia())
             + _bridge(ext))
    return back, front


def scene(ext=0):
    back, front = layers(ext)
    return back + front


def icon_svg(size=1024, rounded=True):
    """Full-bleed icon; rounded=True clips it to an app-icon squircle for
    previews (the stores and launchers round the corners themselves)."""
    k = size / 1024
    body = f'<g transform="scale({k})">{scene()}</g>'
    if rounded:
        r = 0.225 * size
        body = (f'<defs><clipPath id="sq"><rect width="{size}" height="{size}" rx="{r}"/>'
                f'</clipPath></defs><g clip-path="url(#sq)">{body}</g>')
    return svg(size, size, body)


def preview(out):
    tmp = os.path.dirname(os.path.abspath(out))
    jobs = [(icon_svg(1024), os.path.join(tmp, "_k_big.png"), 640, 640)]
    for px in (180, 96, 48):
        jobs.append((icon_svg(1024), os.path.join(tmp, f"_k_{px}.png"), px, px))
    # Android's circle mask, to check nothing important is cut off
    circle = svg(1024, 1024, f'<defs><clipPath id="c"><circle cx="512" cy="512" r="512"/></clipPath>'
                 f'</defs><g clip-path="url(#c)">{scene()}</g>')
    jobs.append((circle, os.path.join(tmp, "_k_circle.png"), 180, 180))
    render(jobs)
    smalls = [os.path.join(tmp, f"_k_{n}.png") for n in ("180", "circle", "96", "48")]
    subprocess.run(["convert", "-background", "#F3F1EC",
                    os.path.join(tmp, "_k_big.png"),
                    "(", *[a for s in smalls for a in (s, "-gravity", "center", "-extent", "200x200")],
                    "-append", ")", "-gravity", "center", "+append",
                    "-bordercolor", "#F3F1EC", "-border", "30", out], check=True)


if __name__ == "__main__":
    if "--mix" in sys.argv:
        use_mix()
    preview(os.path.abspath(sys.argv[sys.argv.index("--preview") + 1]))
    print("ok")
