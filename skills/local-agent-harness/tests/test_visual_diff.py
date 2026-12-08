"""Tests for harness/checks/visual-diff.py (diff logic only, no browser needed).

Run: python3 -I tests/test_visual_diff.py
"""
import os
import subprocess
import sys
import tempfile
import unittest

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "..", "harness", "checks", "visual-diff.py")


def make(path, color=(246, 239, 227), box=None, box_color=(180, 95, 31)):
    img = Image.new("RGB", (400, 200), color)
    if box:
        ImageDraw.Draw(img).rectangle(box, fill=box_color)
    img.save(path)


def run(ref, render, out, threshold="5", *extra):
    return subprocess.run(
        [sys.executable, "-I", SCRIPT, "--reference", ref, "--render", render,
         "--threshold", threshold, "--out", out, *extra],
        capture_output=True, text=True,
    )


class VisualDiffTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.ref = os.path.join(self.dir, "ref.png")
        self.out = os.path.join(self.dir, "out")

    def test_identical_images_pass(self):
        make(self.ref, box=(0, 0, 99, 99))
        render = os.path.join(self.dir, "render.png")
        make(render, box=(0, 0, 99, 99))
        r = run(self.ref, render, self.out)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("diff: 0.0%", r.stdout)

    def test_large_difference_fails_and_names_the_region(self):
        make(self.ref)
        render = os.path.join(self.dir, "render.png")
        # Box in the bottom-right quarter only.
        make(render, box=(200, 100, 399, 199))
        r = run(self.ref, render, self.out)
        self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
        self.assertIn("diff: 25.0%", r.stdout)
        self.assertIn("bottom-right", r.stdout)
        # Machine-readable line for the harness (best attempt = lowest score).
        self.assertIn("\nscore: 25.0\n", "\n" + r.stdout)
        self.assertTrue(os.path.exists(os.path.join(self.out, "compare.png")))

    def test_content_metric_sees_a_small_moved_block(self):
        # A 10x10 block that moved: 0.25% of all pixels, but 100% of the content.
        make(self.ref, box=(10, 10, 19, 19))
        render = os.path.join(self.dir, "render.png")
        make(render, box=(300, 150, 309, 159))
        r = run(self.ref, render, self.out, "5", "--metric", "content")
        self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
        self.assertIn("content diff: 100.0%", r.stdout)
        self.assertIn("\nscore: 100.0\n", "\n" + r.stdout)

    def test_content_metric_ignores_the_background_shade(self):
        # Same block, page background a bit different: content identical.
        make(self.ref, color=(245, 246, 248), box=(10, 10, 59, 59))
        render = os.path.join(self.dir, "render.png")
        make(render, color=(250, 250, 250), box=(10, 10, 59, 59))
        r = run(self.ref, render, self.out, "5", "--metric", "content", "--tolerance", "4")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("content diff: 0.0%", r.stdout)

    def test_content_metric_half_matching(self):
        # Reference: two blocks. Render: only the first one -> half the content differs.
        img = Image.new("RGB", (400, 200), (255, 255, 255))
        d = ImageDraw.Draw(img)
        d.rectangle((0, 0, 49, 49), fill=(0, 0, 0))
        d.rectangle((100, 0, 149, 49), fill=(0, 0, 0))
        img.save(self.ref)
        render = os.path.join(self.dir, "render.png")
        make(render, color=(255, 255, 255), box=(0, 0, 49, 49), box_color=(0, 0, 0))
        r = run(self.ref, render, self.out, "60", "--metric", "content")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("content diff: 50.0%", r.stdout)

    def test_size_mismatch_is_reported(self):
        make(self.ref)
        render = os.path.join(self.dir, "render.png")
        Image.new("RGB", (400, 260), (246, 239, 227)).save(render)
        r = run(self.ref, render, self.out)
        self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
        self.assertIn("size differs", r.stdout)


if __name__ == "__main__":
    unittest.main()
