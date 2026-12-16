"""The Khartoum skyline as a one-colour silhouette.

The same landmarks as khartoum.py (Al-Nilein Mosque, the Corinthia, the
University of Khartoum gate, the pointed tower, the domed tower and the Tuti
bridge), all in a single colour like a shadow, with no sky and no sun. The
details (floor bands, arches, facets) are cut out of the shape, so the mark
has a truly transparent background. Below the bridge the Nile is drawn as
wave lines: two rivers, the Blue and the White Nile, coming in side by side
and meeting in the middle.

    python3 tool/brand/silhouette.py --preview OUT.png
"""
import math
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import khartoum as k  # noqa: E402

TEAL = "#1E6B63"
SAND = "#F4E7CF"
INK = "#13211F"

WAVE_Y = (772, 826, 880)   # the rows of waves under the bridge


def _mask_colours(detail):
    """Draw in mask colours: white is the shape, black is cut out of it."""
    k.SKYLINE = "#fff"
    k.BLUE_NILE = "#fff"
    k.GOLD = k.GOLD_LIGHT = detail
    k._mix = False


def _flat(svg):
    # in a one-colour mark nothing is half see-through
    return re.sub(r'\sopacity="[^"]*"', "", svg)


def _wave(x0, x1, y, amp=9, length=44):
    """A wavy line from x0 to x1."""
    n = max(1, round((x1 - x0) / length))
    step = (x1 - x0) / n
    d = f"M{x0:.1f},{y}"
    for i in range(n):
        d += f" q{step / 4:.1f},{-amp} {step / 2:.1f},0 t{step / 2:.1f},0"
    return d


def _niles():
    """Two rivers as wave lines, side by side, closing in on each other row by
    row until they meet: the Blue and the White Nile at Al-Mogran."""
    paths = []
    for row, y in enumerate(WAVE_Y):
        half = 360 - row * 70          # each row a little shorter
        gap = 80 - row * 40            # the gap between the two rivers closes
        if gap > 0:
            paths.append(_wave(512 - half, 512 - gap / 2, y))
            paths.append(_wave(512 + gap / 2, 512 + half, y))
        else:
            paths.append(_wave(512 - half, 512 + half, y))
    return (f'<g fill="none" stroke="#fff" stroke-width="13" stroke-linecap="round" '
            f'stroke-linejoin="round">' + "".join(f'<path d="{p}"/>' for p in paths) + "</g>")


def _shape():
    """The whole silhouette in mask colours, in the 1024 box."""
    grow = f"translate(512,{k.HORIZON}) scale(1.2) translate(-512,-{k.HORIZON})"
    _mask_colours("#000")
    skyline = (k._city() + k._nilein() + k._university() + k._domed_tower()
               + k._nile_tower() + k._corinthia())
    # the bridge is solid: pylons, cable and deck all in the one colour
    _mask_colours("#fff")
    bridge = k._bridge()
    ground = f'<rect x="96" y="{k.HORIZON - 4}" width="832" height="8" fill="#fff"/>'
    return _flat(f'<g transform="{grow}">{skyline}</g>{ground}{bridge}{_niles()}')


def mark_body(colour, uid="sil"):
    """The silhouette in one colour, transparent everywhere else. The content
    is pulled in from the edges so the bridge's cable ends sit inside."""
    return (f'<defs><mask id="{uid}" maskUnits="userSpaceOnUse" x="-100" y="-100" width="1224" height="1224">'
            f'<rect x="-100" y="-100" width="1224" height="1224" fill="#000"/>'
            f'<g transform="translate(512,512) scale(0.9) translate(-512,-556)">{_shape()}</g></mask>'
            f'<clipPath id="{uid}c"><rect x="0" y="0" width="1024" height="1024"/></clipPath></defs>'
            f'<rect x="0" y="0" width="1024" height="1024" fill="{colour}" mask="url(#{uid})"/>')


def mark_svg(size=1024, colour=TEAL):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 1024 1024">'
            f'{mark_body(colour)}</svg>')


def icon_svg(size=1024, colour=TEAL, bg=SAND, rounded=True):
    r = 1024 * 0.225 if rounded else 0
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 1024 1024">'
            f'<rect width="1024" height="1024" rx="{r}" fill="{bg}"/>{mark_body(colour)}</svg>')


def preview(out):
    """Light and dark icons, the bare mark, and small sizes."""
    import build
    import subprocess
    import tempfile
    tmp = tempfile.mkdtemp()
    jobs = [(icon_svg(1024, TEAL, SAND), f"{tmp}/a.png", 640, 640),
            (icon_svg(1024, SAND, TEAL), f"{tmp}/b.png", 640, 640),
            (icon_svg(1024, SAND, INK), f"{tmp}/c.png", 640, 640),
            (mark_svg(1024, INK), f"{tmp}/d.png", 640, 640)]
    for s in (180, 96, 48):
        jobs.append((icon_svg(1024, TEAL, SAND), f"{tmp}/s{s}.png", s, s))
        jobs.append((icon_svg(1024, SAND, TEAL), f"{tmp}/t{s}.png", s, s))
    build.render(jobs)
    subprocess.run(["convert", "-size", "2840x1000", "xc:#ECE8E0",
                    f"{tmp}/a.png", "-geometry", "+40+40", "-composite",
                    f"{tmp}/b.png", "-geometry", "+720+40", "-composite",
                    f"{tmp}/c.png", "-geometry", "+1400+40", "-composite",
                    "(", "-size", "640x640", "xc:white", f"{tmp}/d.png", "-composite", ")",
                    "-geometry", "+2080+40", "-composite",
                    f"{tmp}/s180.png", "-geometry", "+40+740", "-composite",
                    f"{tmp}/s96.png", "-geometry", "+260+782", "-composite",
                    f"{tmp}/s48.png", "-geometry", "+396+806", "-composite",
                    f"{tmp}/t180.png", "-geometry", "+720+740", "-composite",
                    f"{tmp}/t96.png", "-geometry", "+940+782", "-composite",
                    f"{tmp}/t48.png", "-geometry", "+1076+806", "-composite",
                    out], check=True)


if __name__ == "__main__":
    if "--preview" in sys.argv:
        preview(os.path.abspath(sys.argv[sys.argv.index("--preview") + 1]))
        print("ok")
