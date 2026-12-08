#!/usr/bin/env python3
"""Compare a rendered page with a reference image (mockup). Use as VERIFY_CMD.

Takes a screenshot with headless Chrome (or uses --render), then prints the share of
differing pixels, the worst regions of a 3x3 grid, and writes images the agent can open:
  <out>/render.png   what the page looks like now
  <out>/compare.png  reference (top), render (middle), amplified difference (bottom)
Exit 0 if diff <= threshold, 1 otherwise, 2 on usage or tooling error.

Examples:
  visual-diff.py --reference maquette.png --page build/index.html --size 1280x680 \
                 --threshold 5 --out .visual
  visual-diff.py --reference a.png --render b.png --out .visual

Requires Pillow. Chrome path: env CHROME_BIN, else the macOS app, else
google-chrome / chromium on PATH.
"""
import argparse
import os
import shutil
import subprocess
import sys

try:
    from PIL import Image, ImageChops
except ImportError:
    print("visual-diff: Pillow is required (pip install pillow)")
    sys.exit(2)

PIXEL_TOLERANCE = 16  # per-channel max difference (0-255) still counted as equal
ROWS = ["top", "middle", "bottom"]
COLS = ["left", "center", "right"]


def find_chrome():
    candidates = [
        os.environ.get("CHROME_BIN"),
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        shutil.which("google-chrome"),
        shutil.which("chromium"),
        shutil.which("chromium-browser"),
    ]
    for c in candidates:
        if c and os.path.exists(c):
            return c
    return None


def screenshot(page, size, out_png):
    chrome = find_chrome()
    if not chrome:
        print("visual-diff: no Chrome found (set CHROME_BIN)")
        sys.exit(2)
    url = page if "://" in page else "file://" + os.path.abspath(page)
    w, h = size
    subprocess.run(
        [chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars",
         "--force-device-scale-factor=1", f"--window-size={w},{h}",
         f"--screenshot={out_png}", url],
        capture_output=True, timeout=60,
    )
    if not os.path.exists(out_png):
        print(f"visual-diff: Chrome produced no screenshot for {url}")
        sys.exit(2)


def beyond(diff, tolerance):
    """Mask (L, 0/255) of pixels where any channel of a difference image exceeds tolerance."""
    ch = [c.point(lambda p: 255 if p > tolerance else 0) for c in diff.split()]
    return ImageChops.lighter(ImageChops.lighter(ch[0], ch[1]), ch[2])


def ink(img, tolerance):
    """Mask of the pixels that are not the page background (the most frequent color)."""
    colors = img.getcolors(maxcolors=img.width * img.height)
    background = max(colors)[1]
    return beyond(ImageChops.difference(img, Image.new("RGB", img.size, background)), tolerance)


def region_report(mask, width, height):
    """Share of differing pixels in each cell of a 3x3 grid, worst first."""
    cells = []
    for r, rname in enumerate(ROWS):
        for c, cname in enumerate(COLS):
            box = (c * width // 3, r * height // 3, (c + 1) * width // 3, (r + 1) * height // 3)
            cell = mask.crop(box)
            hist = cell.histogram()
            total = cell.width * cell.height
            share = 100.0 * hist[255] / total if total else 0.0
            label = "center" if (r, c) == (1, 1) else f"{rname}-{cname}"
            cells.append((share, label))
    return sorted(cells, reverse=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--reference", required=True)
    ap.add_argument("--page", help="HTML file or URL to screenshot")
    ap.add_argument("--render", help="already rendered PNG (skips the screenshot)")
    ap.add_argument("--size", default=None, help="WIDTHxHEIGHT, default: reference size")
    ap.add_argument("--threshold", type=float, default=5.0, help="max % of differing pixels")
    ap.add_argument("--metric", choices=["all", "content"], default="all",
                    help="all: share of all pixels; content: share of non-background pixels "
                         "(use it for UI pages, where the background dominates)")
    ap.add_argument("--tolerance", type=int, default=PIXEL_TOLERANCE,
                    help="per-channel difference (0-255) still counted as equal")
    ap.add_argument("--out", default=".visual")
    a = ap.parse_args()
    if not (a.page or a.render):
        print("visual-diff: give --page or --render")
        return 2

    os.makedirs(a.out, exist_ok=True)
    ref = Image.open(a.reference).convert("RGB")
    size = tuple(int(x) for x in a.size.split("x")) if a.size else ref.size

    render_path = os.path.join(a.out, "render.png")
    if a.render:
        if os.path.abspath(a.render) != os.path.abspath(render_path):
            shutil.copyfile(a.render, render_path)
    else:
        screenshot(a.page, size, render_path)
    ren = Image.open(render_path).convert("RGB")

    problems = []
    if ren.size != ref.size:
        problems.append(f"size differs: reference {ref.size[0]}x{ref.size[1]}, "
                        f"render {ren.size[0]}x{ren.size[1]}")
    w, h = min(ref.width, ren.width), min(ref.height, ren.height)
    ref_c, ren_c = ref.crop((0, 0, w, h)), ren.crop((0, 0, w, h))

    diff = ImageChops.difference(ref_c, ren_c)
    mask = beyond(diff, a.tolerance)
    differing = mask.histogram()[255]
    pct = 100.0 * differing / (w * h)

    # Content metric: only pixels that carry something (not the page background) in
    # either image count. On a light UI page the background is most of the pixels, so
    # the plain share of differing pixels stays low even when the layout is wrong.
    content = None
    if a.metric == "content":
        union = ImageChops.lighter(ink(ref_c, a.tolerance), ink(ren_c, a.tolerance))
        wrong = ImageChops.multiply(mask, union)
        total = union.histogram()[255]
        content = 100.0 * wrong.histogram()[255] / total if total else 0.0
        mask = wrong

    heat = diff.point(lambda p: min(255, p * 4))
    compare = Image.new("RGB", (w, h * 3), "white")
    compare.paste(ref_c, (0, 0))
    compare.paste(ren_c, (0, h))
    compare.paste(heat, (0, 2 * h))
    compare.save(os.path.join(a.out, "compare.png"))

    if content is None:
        print(f"diff: {pct:.1f}% of pixels differ (threshold {a.threshold:.1f}%)")
        score = pct
    else:
        print(f"diff: {pct:.1f}% of pixels differ")
        print(f"content diff: {content:.1f}% of content pixels differ (threshold {a.threshold:.1f}%)")
        score = content
    print(f"score: {score:.1f}")
    worst = [f"{label} {share:.0f}%" for share, label in region_report(mask, w, h) if share >= 1]
    if worst:
        print("worst regions: " + ", ".join(worst[:4]))
    for p in problems:
        print(p)
    print(f"open {os.path.join(a.out, 'compare.png')} to see reference (top), "
          f"your render (middle), difference (bottom, bright = different)")

    return 0 if score <= a.threshold and not problems else 1


if __name__ == "__main__":
    sys.exit(main())
