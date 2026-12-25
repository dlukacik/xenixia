#!/usr/bin/env python3
"""xēnixia λ-hearth splash generator (v3: Plymouth theme frames).

    python3 hearth.py                 # writes hearth.svg (frame 0, full 1920x1080, editable)
    python3 hearth.py --frames out/   # writes out/frame-0.svg ... out/frame-47.svg
    python3 hearth.py --wallpaper w.svg   # writes the dim, smaller Limine wallpaper

The frames are cropped to just the fire and wordmark (CROP below), so the
Plymouth script can centre them on any screen. default.nix renders them to
PNG with rsvg-convert at build time, so no images are stored in Git.

How the animation works:
  * The fire's SHAPE is fixed by LAYOUT_SEED, so every frame is the same fire.
  * Each glyph gets its own random phase and "breathes" with a sine wave.
    Because the wave completes whole cycles over FRAMES, the last frame flows
    straight back into the first: a seamless loop.
  * Sparks travel upward along a path; their position is (phase + frame/FRAMES)
    wrapped to 0..1, so they also loop seamlessly.
"""
import random, math, sys, os

LAYOUT_SEED = 7
FRAMES    = 48             # 48 frames @ 24 fps = 2 second loop
W, H      = 1920, 1080
CX        = W / 2
BASE_Y    = 690
ROWS      = 19
CELL_W    = 19
CELL_H    = 23
FONT_MONO = "Paper Mono, monospace"
FONT_WORD = os.environ.get("XENIXIA_WORD_FONT", "PP Kyoto, Cormorant, serif")
WORDMARK  = "xēnixia"
BG        = "#000000"      # pure black, no halo
TEXT      = "#CECDC3"
SPARKS    = 140
CROP      = (CX - 400, 40, 800, 840)   # x, y, width, height of the theme frames
GLOW_TIGHT, GLOW_SOFT = 1.6, 4.5   # per-glyph glow radii (px)

STOPS = [(0.00, "#4385BE"), (0.08, "#8B7EC8"), (0.17, "#CE5D97"),
         (0.30, "#DA702C"), (0.55, "#D0A215"), (0.80, "#DA702C"), (1.00, "#D14D41")]

def hex2rgb(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5))
def lerp_col(t):
    t = min(1, max(0, t))
    for (a, ca), (b, cb) in zip(STOPS, STOPS[1:]):
        if a <= t <= b:
            u = (t - a) / (b - a)
            return "#%02X%02X%02X" % tuple(round(x + (y - x) * u) for x, y in zip(hex2rgb(ca), hex2rgb(cb)))
    return STOPS[-1][1]

# ---- build the fixed layout once ----------------------------------------
rnd = random.Random(LAYOUT_SEED)
cells = []
for r in range(ROWS):
    t = r / (ROWS - 1)
    half = (1 - t) ** 1.25 * 9.5 + 0.3
    n = int(half)
    for c in range(-n - (1 if n else 0), n + (2 if n else 1)):
        edge = abs(c) / (half + 0.5)
        cells.append(dict(
            x=CX + c * CELL_W + rnd.uniform(-1.5, 1.5), y=BASE_Y - r * CELL_H, t=t,
            dens=1.15 - edge ** 2.6 - t * 0.45, p=rnd.random(),
            ph=rnd.random(), spd=rnd.choice([1, 2, 3]),   # whole cycles per loop
            alt=rnd.choice([":", ".", "·"])))
sparks = []
for _ in range(SPARKS):
    sparks.append(dict(
        x0=CX + rnd.gauss(0, 85), drift=rnd.gauss(0, 120), rise=rnd.uniform(260, 520),
        sway=rnd.uniform(4, 18), ph=rnd.random(), spd=rnd.choice([1, 1, 2]),
        ch=rnd.choice(["✦", "·", ".", "λ", "#", "%", "·", "*", "·", "."]),
        size=rnd.choice([12, 14, 16, 18, 20]), bright=rnd.uniform(0.6, 1.0)))

def frame_svg(f, crop=None):
    k = f / FRAMES
    vx, vy, vw, vh = crop or (0, 0, W, H)
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{vw:g}" height="{vh:g}" viewBox="{vx:g} {vy:g} {vw:g} {vh:g}">',
f'''<defs>
  <filter id="glow" x="-100%" y="-100%" width="300%" height="300%">
    <feGaussianBlur in="SourceGraphic" stdDeviation="{GLOW_TIGHT}" result="b1"/>
    <feGaussianBlur in="SourceGraphic" stdDeviation="{GLOW_SOFT}" result="b2"/>
    <feMerge><feMergeNode in="b2"/><feMergeNode in="b1"/><feMergeNode in="SourceGraphic"/></feMerge>
  </filter>
</defs>''',
        f'<rect width="{W}" height="{H}" fill="{BG}"/>',
        f'<g id="fire" font-family="{FONT_MONO}" font-size="22" font-weight="600" text-anchor="middle" filter="url(#glow)">']
    for c in cells:
        wave = math.sin(2 * math.pi * (c["ph"] + c["spd"] * k))       # -1..1
        dens = c["dens"] + wave * (0.12 + 0.25 * c["t"])               # tip dances more
        if c["p"] < dens:          ch = "λ"
        elif c["p"] < dens + 0.18: ch = c["alt"]
        else: continue
        op = max(0.45, min(1, dens + 0.45)) * (0.82 + 0.18 * wave)
        out.append(f'  <text x="{c["x"]:.1f}" y="{c["y"]}" fill="{lerp_col(c["t"])}" opacity="{op:.2f}">{ch}</text>')
    out.append('</g>')
    out.append(f'<g id="sparks" font-family="{FONT_MONO}" text-anchor="middle" filter="url(#glow)">')
    for s in sparks:
        u = (s["ph"] + s["spd"] * k) % 1                                # 0 born .. 1 gone
        y = BASE_Y - 120 - u * s["rise"]
        x = s["x0"] + s["drift"] * u ** 1.5 + math.sin(u * 9 + s["ph"] * 6) * s["sway"]
        fade = math.sin(math.pi * u) ** 0.8                             # fade in & out
        col = lerp_col(0.45 + u * 0.55)
        out.append(f'  <text x="{x:.1f}" y="{y:.1f}" font-size="{s["size"]}" fill="{col}" opacity="{fade*s["bright"]:.2f}">{s["ch"]}</text>')
    out.append('</g>')
    out.append(f'<text id="wordmark" x="{CX}" y="{BASE_Y+150}" font-family="{FONT_WORD}" font-size="64" '
               f'letter-spacing="6" text-anchor="middle" fill="{TEXT}">{WORDMARK}</text>')
    out.append('</svg>')
    return "\n".join(out)

def wallpaper_svg(size=0.6, bottom=880, dim=0.85):
    """Frame 0, shrunk and dimmed, sitting low on the screen under Limine's menu."""
    svg = frame_svg(0).split("\n")
    y = bottom - (CROP[1] + CROP[3]) * size     # the frame's bottom edge lands at `bottom`
    wrap = f'<g opacity="{dim}" transform="translate({CX * (1 - size):.1f} {y:.1f}) scale({size})">'
    bg = svg.index(f'<rect width="{W}" height="{H}" fill="{BG}"/>')
    return "\n".join(svg[:bg + 1] + [wrap] + svg[bg + 1:-1] + ["</g>", "</svg>"])

if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "--frames":
        d = sys.argv[2]; os.makedirs(d, exist_ok=True)
        for f in range(FRAMES):
            open(os.path.join(d, f"frame-{f}.svg"), "w").write(frame_svg(f, CROP))
    elif len(sys.argv) > 2 and sys.argv[1] == "--wallpaper":
        open(sys.argv[2], "w").write(wallpaper_svg())
    else:
        open("hearth.svg", "w").write(frame_svg(0))
