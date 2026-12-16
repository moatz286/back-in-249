"""The Khartoum skyline app icon: an alternative to the Nubian doorway.

    python3 tool/brand/khartoum.py --preview OUT.png

Flat, geometric and without text: the Corinthia hotel (Burj Al-Fateh, the
'egg') in front of a gold sun, the Khartoum Great Mosque to its left, the
Tuti suspension bridge across the front, and below it the meeting of the
pale White Nile and the deep Blue Nile at Al-Mogran.

Drawn on a 1024 canvas. Everything important sits inside the central circle
Android keeps for adaptive icons (about 66% of the width).
"""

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
HORIZON = 640           # where the buildings stand
DECK = 700              # the bridge deck


def _sky():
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
    <rect width="1024" height="1024" fill="url(#sky)"/>"""


def _sun():
    return f'<circle cx="512" cy="{HORIZON - 110}" r="196" fill="url(#sun)"/>'


def _rivers():
    """The White Nile from the left, the Blue Nile from the right, meeting
    in the middle and running on north as one."""
    return f"""
    <rect x="0" y="{HORIZON}" width="1024" height="{1024 - HORIZON}" fill="{BLUE_NILE}"/>
    <path d="M0,{HORIZON} H470 C450,780 330,900 300,1024 H0 Z" fill="{WHITE_NILE}"/>
    <path d="M300,1024 C330,900 450,780 470,{HORIZON} H512 C500,790 420,920 400,1024 Z"
          fill="#6FA6CF"/>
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


def _mosque(cx=318, base=HORIZON):
    """The Great Mosque: a dome on a block between two slim minarets."""
    def minaret(x, h):
        return (f'<rect x="{x - 9}" y="{base - h}" width="18" height="{h}" fill="{SKYLINE}"/>'
                f'<rect x="{x - 15}" y="{base - h * 0.72}" width="30" height="9" fill="{SKYLINE}"/>'
                f'<polygon points="{x - 11},{base - h} {x + 11},{base - h} {x},{base - h - 34}" fill="{SKYLINE}"/>')
    return (f'<rect x="{cx - 70}" y="{base - 90}" width="140" height="90" fill="{SKYLINE}"/>'
            f'<path d="M{cx - 58},{base - 88} A58,62 0 0 1 {cx + 58},{base - 88} Z" fill="{SKYLINE}"/>'
            f'<rect x="{cx - 3}" y="{base - 172}" width="6" height="24" fill="{SKYLINE}"/>'
            + minaret(cx - 78, 200) + minaret(cx + 78, 200))


def _city():
    """Low blocks on either side, so the three landmarks read as a city."""
    blocks = [(150, 60, 56), (196, 95, 34), (640, 110, 44), (686, 160, 38),
              (728, 85, 50), (782, 125, 36), (822, 70, 50)]
    return "".join(f'<rect x="{x}" y="{HORIZON - h}" width="{w}" height="{h}" fill="{SKYLINE}"/>'
                   for x, h, w in blocks)


def _bridge():
    """The Tuti suspension bridge: two gate-shaped pylons, the main cable
    sagging between them, hangers down to the deck."""
    left, right, top = 196, 828, 548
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
            f'<rect x="0" y="{DECK}" width="1024" height="20" fill="{GOLD}"/>'
            f'<rect x="0" y="{DECK + 20}" width="1024" height="8" fill="{SKYLINE}" opacity="0.35"/>'
            + pylon(left) + pylon(right))


def scene():
    # the skyline is drawn a little larger than life, around its foot, so
    # the landmarks still read at launcher size
    grow = f"translate(512,{HORIZON}) scale(1.2) translate(-512,-{HORIZON})"
    return (_sky() + _rivers()
            + f'<defs><clipPath id="land"><rect width="1024" height="{HORIZON}"/></clipPath></defs>'
            + f'<g clip-path="url(#land)"><g transform="{grow}">'
            + f'{_sun() + _city() + _mosque() + _corinthia()}</g></g>'
            + _bridge())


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
    preview(os.path.abspath(sys.argv[sys.argv.index("--preview") + 1]))
    print("ok")
