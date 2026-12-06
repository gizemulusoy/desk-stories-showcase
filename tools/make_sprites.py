"""Desk Stories — placeholder pixel-art sprite generator (v2, 3/4 view).

Every sprite is drawn at 1x pixel scale; the game shows them scaled 3x with
nearest filtering. When an artist delivers a real sprite, dropping it into
assets/sprites/ under the same name is enough.

3/4 view rule: flat items are drawn as a top face plus a thin front face
(thickness); standing items (cups, jars, figurines) as an elliptical opening
plus a body. Light comes from the top left.

Usage:  python tools/make_sprites.py [contact_sheet.png]
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "sprites")

# --- palette ("Sunset pastel" plus navy and mustard) ------------------------
OL = "#2b1d2e"          # outline: dark plum
NAVY_D = "#1d2540"
NAVY = "#2d3a5e"
NAVY_M = "#3b4a7a"
INDIGO = "#2d2a4a"
LAV = "#6c5b9e"
LAV_L = "#8f7cc0"
CORAL = "#ff8a65"
CORAL_D = "#d9614a"
TEAL = "#4fc1b3"
TEAL_D = "#2f8f86"
MUSTARD = "#f2b134"
MUSTARD_D = "#c28420"
YELLOW = "#ffd166"
CREAM = "#fff4e0"
CREAM_D = "#ecd9bb"
ROSE = "#e86a92"
WOOD = "#e0a868"
WOOD_D = "#a8693a"
PAPER = "#fbf3e4"
STEEL = "#b7bfd0"
BRASS = "#e8b44a"


def C(c, a=255):
    if isinstance(c, tuple):
        return c if len(c) == 4 else c + (a,)
    c = c.lstrip("#")
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), a)


def mix(c1, c2, t):
    a, b = C(c1), C(c2)
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)


def lt(c, t=0.2):
    return mix(c, "#fff8ec", t)


def dk(c, t=0.2):
    return mix(c, "#24152a", t)


# --- canvas -----------------------------------------------------------------

class S:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def r(self, x, y, w, h, c):
        if w > 0 and h > 0:
            self.d.rectangle([x, y, x + w - 1, y + h - 1], fill=C(c))

    def p(self, x, y, c):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.w and 0 <= y < self.h:
            self.im.putpixel((x, y), C(c))

    def clear(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.im.putpixel((int(x), int(y)), (0, 0, 0, 0))

    def e(self, x, y, w, h, c):
        if w > 0 and h > 0:
            self.d.ellipse([x, y, x + w - 1, y + h - 1], fill=C(c))

    def ering(self, x, y, w, h, c, width=1):
        self.d.ellipse([x, y, x + w - 1, y + h - 1], outline=C(c), width=width)

    def l(self, x0, y0, x1, y1, c, width=1):
        self.d.line([x0, y0, x1, y1], fill=C(c), width=width)

    def poly(self, pts, c):
        self.d.polygon(pts, fill=C(c))

    def bevel(self, x, y, w, h, c, k=0.22):
        self.r(x, y, w, h, c)
        self.r(x, y, w, 1, lt(c, k))
        self.r(x, y, 1, h, lt(c, k * 0.6))
        self.r(x, y + h - 1, w, 1, dk(c, k))
        self.r(x + w - 1, y, 1, h, dk(c, k * 0.8))

    def slab(self, x, y, w, h, depth, top, front=None, k=0.22):
        """3/4: top face with thickness (front face) below it."""
        front = front or dk(top, 0.32)
        self.r(x, y + h, w, depth, front)
        self.r(x, y + h, w, 1, dk(top, 0.15))
        self.bevel(x, y, w, h, top, k)

    def cyl(self, x, y, w, body, top, side=None, rim=None, inner=None):
        """3/4 cylinder: elliptical opening on top, body below. (x, y) is the top left."""
        eh = max(4, w // 2)
        side = side or top
        self.e(x, y + body, w, eh, dk(side, 0.3))
        self.r(x, y + eh // 2, w, body, side)
        self.r(x, y + eh // 2, max(1, w // 6), body, lt(side, 0.25))
        self.r(x + w - max(1, w // 5), y + eh // 2, max(1, w // 5), body, dk(side, 0.22))
        self.e(x, y, w, eh, rim or lt(top, 0.1))
        if inner:
            self.e(x + 2, y + 1, w - 4, eh - 2, inner)

    def text_lines(self, x, y, w, rows, c, gap=2, seed=1):
        rnd = random.Random(seed)
        for i in range(rows):
            ww = w - rnd.randint(0, max(1, w // 3))
            self.r(x, y + i * gap, ww, 1, c)

    def pattern(self, x, y, rows, c):
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch == "#":
                    self.p(x + i, y + j, c)

    def sparkle(self, x, y, c="#ffffff"):
        self.p(x, y, c)

    def outline(self, col=OL):
        src = self.im.copy().load()
        px = self.im.load()
        for y in range(self.h):
            for x in range(self.w):
                if src[x, y][3] == 0:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < self.w and 0 <= ny < self.h and src[nx, ny][3] > 0:
                            px[x, y] = C(col)
                            break

    def save(self, name, ol=True, col=OL):
        if ol:
            self.outline(col)
        self.im.save(os.path.join(OUT, name + ".png"))
        SHEET.append((name, self.im))


SHEET = []


# ============================================================================
# ITEMS
# ============================================================================

def pen(name, body="#2c3e66", band=BRASS):
    s = S(38, 11)
    s.r(3, 7, 30, 2, dk(body, 0.5))                   # bottom shadow / thickness
    s.r(3, 3, 5, 5, dk(body, 0.1))
    s.bevel(6, 2, 20, 6, body)
    s.r(7, 3, 18, 1, lt(body, 0.4))
    s.r(17, 2, 2, 6, band)
    s.p(17, 3, lt(band, 0.5))
    s.r(9, 2, 1, 4, band)
    s.poly([(26, 2), (33, 4), (34, 5), (33, 6), (26, 7)], "#d3d8e2")
    s.l(27, 3, 32, 4, "#f4f6fa")
    s.p(34, 5, BRASS)
    s.p(35, 5, MUSTARD_D)
    s.save(name)


def pencil(name, body=MUSTARD, broken=False):
    s = S(38, 11 if broken else 9)

    def seg(x0, x1, y, eraser, tip):
        x = x0
        s.r(x0, y + 5, x1 - x0, 1, dk(body, 0.45))
        if eraser:
            s.bevel(x, y, 4, 5, "#f59fb0")
            s.bevel(x + 4, y, 2, 5, STEEL)
            x += 6
        end = x1 - (6 if tip else 0)
        s.bevel(x, y, end - x, 5, body)
        s.r(x, y + 1, end - x, 1, lt(body, 0.35))
        s.r(x, y + 3, end - x, 1, dk(body, 0.12))
        if tip:
            s.poly([(end, y), (x1 - 1, y + 2), (end, y + 4)], "#f2d3a2")
            s.p(x1 - 1, y + 2, "#3a3040")
            s.p(x1 - 2, y + 2, "#3a3040")

    if broken:
        seg(1, 16, 1, True, False)
        s.p(16, 2, lt(body, 0.3))
        s.p(15, 5, dk(body, 0.3))
        seg(20, 37, 4, False, True)
        s.p(20, 4, "#f2d3a2")
        s.p(20, 8, "#f2d3a2")
    else:
        seg(1, 37, 1, True, True)
    s.save(name)


def book(name, w, h, color, label=CREAM, emblem=None, depth=4):
    s = S(w, h + depth)
    s.r(1, h - 1, w - 2, depth, PAPER)                 # page edges (front face)
    for x in range(3, w - 3, 2):
        s.p(x, h + depth // 2 - 1, CREAM_D)
    s.r(1, h - 1, 2, depth, dk(color, 0.2))
    s.r(w - 3, h - 1, 2, depth, dk(color, 0.2))
    s.r(1, h + depth - 2, w - 2, 1, dk(color, 0.25))
    s.bevel(1, 1, w - 2, h - 2, color)
    s.r(1, 1, 3, h - 2, dk(color, 0.28))
    s.r(4, 1, 1, h - 2, lt(color, 0.18))
    s.bevel(7, 4, w - 12, 6, label, 0.12)
    s.text_lines(8, 6, w - 15, 2, dk(label, 0.45), seed=w)
    if emblem:
        cx, cy = w // 2 + 1, h // 2 + 3
        s.e(cx - 4, cy - 4, 8, 8, dk(emblem, 0.2))
        s.e(cx - 4, cy - 5, 8, 8, emblem)
        s.e(cx - 2, cy - 3, 3, 3, lt(emblem, 0.5))
    s.r(6, h - 6, w - 10, 1, lt(color, 0.15))
    s.save(name)


def notebook(name, color="#3d6aa3"):
    s = S(31, 37)
    s.r(4, 32, 26, 3, PAPER)
    s.r(4, 34, 26, 1, dk(color, 0.3))
    s.bevel(4, 1, 26, 32, color)
    s.r(4, 1, 1, 32, dk(color, 0.3))
    for y in range(3, 32, 4):
        s.r(1, y, 5, 2, "#d9dde6")
        s.p(1, y, "#8f96a8")
    s.bevel(9, 5, 17, 9, CREAM, 0.1)
    s.text_lines(11, 7, 13, 3, "#8090b0", seed=3)
    s.r(9, 25, 17, 2, lt(color, 0.2))
    s.save(name)


def cup(name, color=CREAM, dirty=False, liquid="#6b3f26"):
    s = S(28, 26)
    w, body = 20, 11
    s.ering(19, 9, 8, 10, dk(color, 0.12), 2)
    s.cyl(2, 2, w, body, color, side=color, rim=lt(color, 0.3), inner=dk(color, 0.12))
    if dirty:
        s.e(5, 4, 14, 6, liquid)
        s.e(7, 5, 6, 2, lt(liquid, 0.25))
        s.p(15, 8, dk(liquid, 0.3))
        s.r(4, 13, 2, 3, dk(liquid, 0.1))
    else:
        s.e(5, 4, 14, 6, "#fffaf2")
        s.p(8, 5, "#ffffff")
        s.p(9, 5, "#ffffff")
    s.r(8, 15, 6, 3, lt(color, 0.35))
    s.save(name)


def crumpled(name, seed, w=20, h=19, color="#f1ebdd"):
    rnd = random.Random(seed)
    s = S(w, h)
    pts, sh = [], []
    n = 10
    for i in range(n):
        a = i * math.tau / n + rnd.uniform(-0.2, 0.2)
        rr = rnd.uniform(0.72, 1.0)
        x = w / 2 - 0.5 + math.cos(a) * (w / 2 - 1.5) * rr
        y = h / 2 - 1.5 + math.sin(a) * (h / 2 - 2.5) * rr
        pts.append((x, y))
        sh.append((x, y + 2))
    s.poly(sh, dk(color, 0.3))
    s.poly(pts, color)
    for _ in range(4):
        x0, y0 = rnd.randint(4, w - 6), rnd.randint(3, h - 7)
        x1, y1 = x0 + rnd.randint(-4, 4), y0 + rnd.randint(-3, 3)
        s.l(x0, y0, x1, y1, dk(color, 0.2))
        s.p(x0 + 1, y0 - 1, "#ffffff")
    s.save(name)


def letter(name, color="#f6e6c8", seal=CORAL_D, empty_stamp=True):
    s = S(38, 26)
    s.r(1, 23, 36, 2, dk(color, 0.3))
    s.bevel(1, 1, 36, 23, color, 0.12)
    s.l(1, 1, 18, 12, dk(color, 0.22))
    s.l(36, 1, 19, 12, dk(color, 0.22))
    s.l(1, 23, 14, 14, dk(color, 0.12))
    s.l(36, 23, 23, 14, dk(color, 0.12))
    s.e(15, 10, 7, 6, dk(seal, 0.2))
    s.e(15, 9, 7, 6, seal)
    s.p(17, 10, lt(seal, 0.5))
    if empty_stamp:
        for x in range(28, 35, 2):
            s.p(x, 3, dk(color, 0.25))
            s.p(x, 10, dk(color, 0.25))
        for y in range(3, 11, 2):
            s.p(28, y, dk(color, 0.25))
            s.p(34, y, dk(color, 0.25))
    s.text_lines(4, 17, 10, 3, dk(color, 0.3), seed=8)
    s.save(name)


STAMP_MOTIFS = {
    "tulip": ["..#.#..", "..###..", "..###..", "...#...", ".#.#.#.", "..###..", "...#..."],
    "dot": ["..###..", ".#####.", "#######", "#######", "#######", ".#####.", "..###.."],
    "bird": [".......", ".##....", "####...", ".######", "..####.", "...#...", "......."],
    "wave": [".......", ".#...#.", "#.#.#.#", ".......", ".#...#.", "#.#.#.#", "......."],
    "tower": ["...#...", "...#...", "..###..", "..#.#..", ".#####.", ".#...#.", "#######"],
    "heart": [".##.##.", "#######", "#######", ".#####.", "..###..", "...#...", "......."],
    "anchor": ["...#...", "..#.#..", "...#...", ".#####.", "...#...", "#..#..#", ".#####."],
}


def stamp(name, color, motif):
    s = S(14, 17)
    s.r(2, 15, 11, 1, (0, 0, 0, 60))
    s.r(1, 1, 12, 14, "#fffaf0")
    for x in range(1, 13, 2):
        s.clear(x, 1)
        s.clear(x, 14)
    for y in range(1, 15, 2):
        s.clear(1, y)
        s.clear(12, y)
    s.r(3, 3, 8, 10, color)
    s.pattern(3, 4, STAMP_MOTIFS[motif], lt(color, 0.65))
    s.save(name, col=dk("#c9bfa9", 0.35))


def bill(name="bill"):
    s = S(31, 39)
    s.r(1, 36, 29, 2, CREAM_D)
    s.bevel(1, 1, 29, 36, "#fbf8f1", 0.08)
    s.r(4, 4, 23, 4, "#bfd0e6")
    s.text_lines(4, 11, 22, 8, "#cfc8bb", gap=3, seed=4)
    red = CORAL_D
    s.l(8, 30, 25, 24, red)
    s.l(9, 33, 26, 27, red)
    s.l(8, 30, 9, 33, red)
    s.l(25, 24, 26, 27, red)
    s.l(12, 29, 22, 26, red)
    s.save(name)


def wood_box(name, locked=True, color="#a8693a", lining="#9b2d4a", w=36, h=18, depth=11):
    s = S(w, h + depth + 1)
    s.r(1, h, w - 2, depth, dk(color, 0.18))
    s.r(1, h, w - 2, 1, dk(color, 0.35))
    for (x, y) in ((1, h + depth - 3), (w - 4, h + depth - 3)):
        s.r(x, y, 3, 3, BRASS)
    if locked:
        s.bevel(1, 1, w - 2, h - 1, color)
        s.r(3, 3, w - 6, 1, lt(color, 0.3))
        s.r(4, 7, w - 8, 1, dk(color, 0.12))
        s.bevel(w // 2 - 3, h - 2, 6, 7, BRASS)
        s.p(w // 2, h + 1, "#3a2614")
        s.p(w // 2, h + 2, "#3a2614")
    else:
        s.r(1, 1, w - 2, h - 1, dk(color, 0.5))
        s.r(3, 3, w - 6, h - 4, lining)
        s.r(3, 3, w - 6, 2, dk(lining, 0.3))
        s.p(7, 7, lt(lining, 0.35))
    for (x, y) in ((1, 1), (w - 4, 1)):
        s.r(x, y, 3, 3, BRASS)
    s.save(name)


def key(name, color=BRASS):
    s = S(22, 11)
    s.r(9, 7, 11, 1, dk(color, 0.45))
    s.e(1, 1, 8, 8, color)
    s.d.ellipse([3, 3, 6, 6], fill=(0, 0, 0, 0))
    s.r(9, 4, 10, 2, color)
    s.r(15, 6, 2, 3, color)
    s.r(18, 6, 2, 2, color)
    s.p(2, 3, lt(color, 0.5))
    s.r(10, 4, 8, 1, lt(color, 0.35))
    s.save(name)


def photo(name, tone="#c49a6c", torn="right", figure="woman"):
    s = S(26, 31)
    s.r(1, 28, 24, 2, CREAM_D)
    s.bevel(1, 1, 24, 28, "#fbf6ec", 0.08)
    s.r(3, 3, 20, 20, tone)
    s.r(3, 3, 20, 7, lt(tone, 0.22))
    fx = 13 if torn == "right" else 12
    hc = dk(tone, 0.45)
    s.e(fx - 3, 8, 7, 7, hc)
    s.r(fx - 5, 15, 11, 8, hc)
    if figure == "woman":
        s.r(fx - 4, 9, 2, 8, dk(tone, 0.55))
        s.r(fx + 3, 9, 2, 8, dk(tone, 0.55))
    else:
        s.r(fx - 4, 7, 9, 2, dk(tone, 0.6))
    s.text_lines(4, 25, 12, 1, "#b8ad99", seed=2)
    x = 24 if torn == "right" else 1
    for y in range(1, 30):
        if (y // 2) % 2 == 0:
            s.clear(x, y)
            s.clear(x - 1 if torn == "right" else x + 1, y)
    s.save(name)


def ticket(name, color=CORAL):
    s = S(34, 17)
    s.r(1, 14, 32, 2, dk(color, 0.35))
    s.bevel(1, 1, 32, 14, color, 0.15)
    for y in (6, 7, 8):
        s.clear(1, y)
        s.clear(32, y)
    for y in range(2, 15, 2):
        s.p(24, y, dk(color, 0.35))
    s.r(4, 4, 16, 2, lt(color, 0.55))
    s.text_lines(4, 8, 16, 3, dk(color, 0.3), seed=5)
    s.r(26, 4, 4, 8, dk(color, 0.2))
    s.save(name)


def magazine(name, cover, accent, title=CREAM, seed=1):
    rnd = random.Random(seed)
    s = S(30, 38)
    s.r(1, 35, 28, 2, PAPER)
    s.r(1, 36, 28, 1, CREAM_D)
    s.bevel(1, 1, 28, 35, cover, 0.15)
    s.r(3, 3, 24, 6, title)
    s.r(5, 5, 16, 2, dk(title, 0.5))
    s.e(6, 12, 18, 16, accent)
    s.e(9, 14, 8, 6, lt(accent, 0.4))
    for i in range(3):
        s.r(4, 29 + i * 2, rnd.randint(10, 20), 1, lt(cover, 0.5))
    s.save(name)


def magazine_stack(name="magazine_stack"):
    s = S(34, 30)
    cols = [TEAL, CORAL, LAV, MUSTARD]
    for i, c in enumerate(cols):
        y = 18 - i * 4
        x = 1 + (i % 2) * 2
        s.r(x, y + 8, 30, 2, PAPER)
        s.bevel(x, y, 30, 9, c, 0.15)
        s.r(x + 3, y + 2, 10, 2, CREAM)
    s.save(name)


def figurine_cat(name="figurine_cat", color="#f6efe6"):
    s = S(20, 27)
    s.e(3, 22, 14, 4, (0, 0, 0, 70))
    s.e(3, 11, 14, 14, color)
    s.e(5, 2, 11, 11, color)
    s.poly([(5, 5), (6, 0), (9, 3)], color)
    s.poly([(12, 3), (15, 0), (16, 5)], color)
    s.p(7, 2, ROSE)
    s.p(14, 2, ROSE)
    s.p(8, 7, "#2b1d2e")
    s.p(13, 7, "#2b1d2e")
    s.p(10, 9, ROSE)
    s.p(11, 9, ROSE)
    s.r(4, 14, 3, 2, MUSTARD)
    s.e(13, 17, 6, 3, color)
    s.r(5, 12, 10, 1, lt(color, 0.3))
    s.r(14, 13, 2, 8, dk(color, 0.12))
    s.save(name)


def figurine_owl(name="figurine_owl", color=TEAL):
    s = S(18, 25)
    s.e(2, 20, 14, 4, (0, 0, 0, 70))
    s.e(2, 4, 14, 19, color)
    s.poly([(3, 6), (4, 1), (7, 4)], color)
    s.poly([(11, 4), (14, 1), (15, 6)], color)
    s.e(3, 6, 6, 6, CREAM)
    s.e(9, 6, 6, 6, CREAM)
    s.p(5, 8, OL)
    s.p(6, 8, OL)
    s.p(11, 8, OL)
    s.p(12, 8, OL)
    s.poly([(8, 11), (10, 11), (9, 13)], MUSTARD)
    s.e(5, 13, 8, 8, lt(color, 0.35))
    for y in (15, 17):
        s.p(7, y, dk(color, 0.2))
        s.p(10, y, dk(color, 0.2))
    s.save(name)


def figurine_elephant(name="figurine_elephant", color="#9fb3d8"):
    s = S(28, 22)
    s.e(3, 18, 22, 4, (0, 0, 0, 70))
    s.e(6, 4, 18, 13, color)
    s.e(1, 3, 11, 10, color)
    s.r(2, 10, 3, 8, color)
    s.e(0, 4, 6, 7, dk(color, 0.12))
    for x in (8, 12, 17, 21):
        s.r(x, 14, 3, 5, dk(color, 0.1))
    s.p(5, 6, OL)
    s.r(8, 6, 14, 2, CORAL)
    s.r(8, 6, 14, 1, lt(CORAL, 0.3))
    s.r(9, 5, 12, 1, lt(color, 0.35))
    s.save(name)


def clock(name="clock", color=CORAL):
    s = S(24, 27)
    s.e(3, 23, 18, 3, (0, 0, 0, 70))
    s.e(2, 0, 7, 6, MUSTARD)
    s.e(15, 0, 7, 6, MUSTARD)
    s.r(10, 1, 4, 3, MUSTARD_D)
    s.e(1, 3, 22, 21, dk(color, 0.2))
    s.e(1, 2, 22, 21, color)
    s.e(4, 5, 16, 15, CREAM)
    s.l(12, 12, 12, 7, OL)
    s.l(12, 12, 16, 13, OL)
    for (x, y) in ((12, 6), (18, 12), (12, 18), (6, 12)):
        s.p(x, y, dk(CREAM, 0.4))
    s.r(4, 22, 3, 3, dk(color, 0.3))
    s.r(17, 22, 3, 3, dk(color, 0.3))
    s.p(6, 6, "#ffffff")
    s.save(name)


def glasses(name="glasses", frame="#3a3048"):
    s = S(30, 13)
    s.ering(1, 2, 12, 10, frame, 2)
    s.ering(17, 2, 12, 10, frame, 2)
    s.e(3, 4, 8, 6, (190, 225, 240, 150))
    s.e(19, 4, 8, 6, (190, 225, 240, 150))
    s.p(4, 5, "#ffffff")
    s.p(20, 5, "#ffffff")
    s.l(13, 6, 16, 6, frame)
    s.l(0, 4, 2, 2, frame)
    s.l(29, 4, 27, 2, frame)
    s.save(name)


def candle(name="candle", color=CREAM):
    s = S(18, 30)
    s.e(1, 23, 16, 6, dk(BRASS, 0.2))
    s.e(1, 22, 16, 6, BRASS)
    s.e(4, 23, 10, 3, lt(BRASS, 0.3))
    s.cyl(5, 8, 8, 15, color, side=color, rim=lt(color, 0.3))
    s.r(8, 4, 1, 5, OL)
    s.e(7, 0, 4, 6, YELLOW)
    s.p(8, 2, "#ffffff")
    s.r(6, 12, 1, 5, lt(color, 0.5))
    s.save(name)


def candle_burnt(name="candle_burnt"):
    s = S(18, 22)
    s.e(1, 15, 16, 6, dk(BRASS, 0.2))
    s.e(1, 14, 16, 6, BRASS)
    s.cyl(5, 9, 8, 6, "#e8dcc6", rim="#d6c9b0")
    s.r(8, 6, 1, 4, OL)
    s.r(4, 13, 3, 3, "#efe4cf")
    s.save(name)


def matchbox(name="matchbox"):
    s = S(22, 15)
    s.slab(1, 1, 20, 9, 4, CORAL)
    s.r(4, 3, 14, 5, CREAM)
    s.e(8, 3, 6, 5, MUSTARD)
    s.r(1, 10, 20, 2, "#7a4a3a")
    s.save(name)


def stapler(name="stapler", color=TEAL):
    s = S(34, 14)
    s.r(1, 8, 32, 5, dk(color, 0.4))
    s.bevel(1, 3, 32, 6, color)
    s.r(3, 4, 26, 1, lt(color, 0.4))
    s.r(26, 2, 6, 3, STEEL)
    s.r(2, 9, 30, 1, STEEL)
    s.save(name)


def tape(name="tape"):
    s = S(22, 19)
    s.e(1, 5, 20, 13, dk(MUSTARD, 0.35))
    s.e(1, 2, 20, 13, MUSTARD)
    s.e(6, 5, 10, 7, (0, 0, 0, 0))
    s.d.ellipse([6, 5, 15, 11], fill=(0, 0, 0, 0))
    s.ering(5, 4, 12, 9, lt(MUSTARD, 0.35))
    s.save(name)


def scissors(name="scissors", color=CORAL):
    s = S(32, 16)
    s.ering(1, 1, 10, 8, color, 2)
    s.ering(1, 7, 10, 8, color, 2)
    s.poly([(10, 6), (31, 3), (31, 5), (12, 8)], STEEL)
    s.poly([(10, 9), (31, 11), (31, 12), (12, 10)], dk(STEEL, 0.15))
    s.p(12, 8, OL)
    s.save(name)


def ruler(name="ruler"):
    s = S(40, 9)
    s.slab(1, 1, 38, 5, 2, YELLOW)
    for x in range(3, 37, 3):
        s.r(x, 1, 1, 2 if x % 6 else 3, dk(YELLOW, 0.5))
    s.save(name)


def eraser(name="eraser", color="#f59fb0"):
    s = S(14, 11)
    s.slab(1, 1, 12, 6, 3, color)
    s.r(1, 1, 5, 6, "#5fa0d8")
    s.save(name)


def sharpener(name="sharpener", color=TEAL):
    s = S(12, 11)
    s.slab(1, 1, 10, 6, 3, color)
    s.e(4, 3, 4, 3, OL)
    s.r(7, 2, 3, 1, STEEL)
    s.save(name)


def button_jar(name="button_jar"):
    s = S(24, 30)
    s.cyl(2, 7, 20, 18, "#cfe8ef", side="#bfe0ea", rim="#e6f6fa")
    rnd = random.Random(7)
    for _ in range(14):
        x, y = rnd.randint(4, 18), rnd.randint(11, 24)
        c = rnd.choice([CORAL, TEAL, MUSTARD, ROSE, LAV_L, CREAM])
        s.e(x, y, 3, 3, c)
    s.bevel(3, 2, 18, 6, CORAL)
    s.r(4, 3, 16, 1, lt(CORAL, 0.4))
    s.r(4, 12, 2, 12, (255, 255, 255, 140))
    s.save(name)


def camera(name="camera"):
    s = S(36, 25)
    s.r(2, 20, 32, 4, "#22252e")
    s.bevel(2, 6, 32, 15, "#3a3f4a")
    s.r(2, 10, 32, 6, "#8a5a3a")
    s.bevel(5, 3, 7, 4, "#3a3f4a")
    s.bevel(24, 3, 6, 4, STEEL)
    s.e(11, 6, 16, 16, "#22252e")
    s.e(13, 8, 12, 12, "#4a5568")
    s.e(15, 10, 8, 8, "#2a6f8f")
    s.p(17, 12, "#ffffff")
    s.p(18, 12, "#bfe8ff")
    s.save(name)


def postcard(name, sky="#7fb3d5", sea="#3b6ea8", sun=YELLOW):
    s = S(34, 25)
    s.r(1, 22, 32, 2, CREAM_D)
    s.bevel(1, 1, 32, 22, "#fbf6ea", 0.08)
    s.r(3, 3, 14, 18, sky)
    s.r(3, 13, 14, 8, sea)
    s.e(11, 5, 5, 5, sun)
    s.l(3, 15, 16, 13, lt(sea, 0.4))
    s.r(19, 4, 1, 16, "#d6ccb7")
    s.text_lines(21, 10, 10, 4, "#b8ad99", gap=3, seed=6)
    for x in range(26, 32, 2):
        s.p(x, 3, "#c9bfa9")
        s.p(x, 8, "#c9bfa9")
    s.save(name)


def ink_bottle(name="ink_bottle"):
    s = S(18, 24)
    s.cyl(2, 8, 14, 11, "#2a2f5a", side="#2a2f5a", rim="#3b4a7a")
    s.cyl(5, 2, 8, 5, OL, side="#3a3048", rim="#4a4060")
    s.r(4, 13, 10, 5, CREAM)
    s.r(5, 15, 7, 1, NAVY_M)
    s.p(4, 11, (255, 255, 255, 180))
    s.save(name)


def succulent(name="succulent"):
    s = S(26, 28)
    s.cyl(4, 13, 18, 9, CORAL, side=CORAL, rim=lt(CORAL, 0.2), inner="#6b4a2a")
    for i, (x, y) in enumerate([(13, 8), (8, 10), (18, 10), (11, 4), (15, 5), (13, 1)]):
        s.e(x - 4, y, 8, 8, "#5bbf7a" if i % 2 else "#7cd38e")
        s.p(x - 1, y + 2, lt("#7cd38e", 0.4))
    s.save(name)


def paperclip(name="paperclip", color=STEEL):
    s = S(14, 8)
    s.d.rounded_rectangle([1, 1, 12, 6], radius=2, outline=C(color), width=1)
    s.d.rounded_rectangle([3, 2, 10, 5], radius=1, outline=C(lt(color, 0.3)), width=1)
    s.save(name, ol=False)


def sewing_button(name, color):
    s = S(10, 10)
    s.e(1, 2, 8, 7, dk(color, 0.35))
    s.e(1, 1, 8, 7, color)
    s.ering(2, 2, 6, 5, dk(color, 0.15))
    for (x, y) in ((4, 4), (5, 4), (4, 5), (5, 5)):
        s.p(x, y, dk(color, 0.45))
    s.p(3, 2, lt(color, 0.5))
    s.save(name)


def coin(name="coin", color=BRASS):
    s = S(11, 10)
    s.e(1, 2, 9, 7, dk(color, 0.35))
    s.e(1, 1, 9, 7, color)
    s.ering(2, 2, 7, 5, dk(color, 0.12))
    s.p(3, 2, "#fff6d6")
    s.save(name)


def thimble(name="thimble"):
    s = S(10, 12)
    s.cyl(1, 1, 8, 7, STEEL, side=STEEL)
    for y in (4, 6, 8):
        for x in (3, 5, 7):
            s.p(x, y, dk(STEEL, 0.3))
    s.save(name)


def safety_pin(name="safety_pin"):
    s = S(18, 7)
    s.l(2, 2, 15, 2, STEEL)
    s.l(2, 4, 15, 4, STEEL)
    s.ering(13, 1, 4, 5, STEEL)
    s.r(1, 1, 3, 5, BRASS)
    s.save(name, ol=False)


def rubber_band(name="rubber_band", color=MUSTARD):
    s = S(14, 10)
    s.ering(1, 1, 12, 8, color, 1)
    s.ering(2, 2, 10, 6, dk(color, 0.2), 1)
    s.save(name, ol=False)


def marble(name="marble", color=TEAL):
    s = S(9, 9)
    s.e(1, 1, 7, 7, color)
    s.l(2, 5, 6, 3, lt(color, 0.5))
    s.p(3, 2, "#ffffff")
    s.save(name)


def earring(name="earring", color=ROSE):
    s = S(9, 13)
    s.ering(2, 1, 5, 5, BRASS)
    s.e(2, 6, 5, 6, color)
    s.p(3, 7, "#ffffff")
    s.save(name)


def battery(name="battery"):
    s = S(18, 9)
    s.slab(1, 1, 15, 5, 2, "#3a3f4a")
    s.r(1, 1, 5, 5, MUSTARD)
    s.r(16, 2, 1, 3, STEEL)
    s.save(name)


def receipt(name="receipt"):
    s = S(14, 22)
    s.r(1, 1, 12, 20, "#fbfaf6")
    for y in range(21, 22):
        for x in range(1, 13, 2):
            s.clear(x, y)
    s.text_lines(3, 4, 8, 6, "#c7c2b8", gap=2, seed=11)
    s.r(3, 17, 8, 1, "#7a7366")
    s.save(name)


# --- level 2: studio ---------------------------------------------------------

def brush(name, handle=CORAL, tip="#e2c08e", dirty=None):
    s = S(38, 10)
    s.r(2, 6, 32, 2, dk(handle, 0.5))
    s.bevel(1, 2, 20, 4, handle)
    s.r(2, 3, 18, 1, lt(handle, 0.4))
    s.bevel(21, 2, 5, 4, STEEL)
    t = dirty or tip
    s.poly([(26, 1), (33, 3), (34, 4), (33, 5), (26, 6)], t)
    if dirty:
        s.p(30, 3, lt(dirty, 0.3))
        s.p(28, 5, dk(dirty, 0.3))
        s.p(31, 4, "#5bbf7a")
    else:
        s.l(27, 3, 32, 4, lt(t, 0.3))
    s.save(name)


def tube(name, color, dried=False):
    s = S(14, 32)
    body = "#eef0f4" if not dried else "#d3cdc0"
    s.poly([(2, 1), (11, 1), (12, 3), (12, 22), (8, 25), (5, 25), (1, 22), (1, 3)], body)
    s.r(11, 4, 1, 18, dk(body, 0.2))
    s.r(2, 2, 9, 2, dk(body, 0.25))
    s.r(2, 7, 10, 12, color if not dried else dk(color, 0.45))
    s.r(2, 7, 10, 1, lt(color, 0.35))
    s.r(3, 10, 6, 1, lt(color, 0.6) if not dried else dk(color, 0.3))
    s.cyl(4, 24, 6, 4, dk(color, 0.15) if not dried else "#6b6458")
    if dried:
        s.l(3, 21, 10, 19, "#a39c8e")
        s.p(9, 5, "#a39c8e")
    s.save(name)


def palette(name, dirty=False):
    s = S(38, 29)
    wood = "#d9a464"
    s.e(1, 4, 36, 24, dk(wood, 0.35))
    s.e(1, 1, 36, 25, wood)
    s.d.ellipse([24, 15, 30, 20], fill=(0, 0, 0, 0))
    s.e(4, 3, 10, 4, lt(wood, 0.3))
    for c, x, y in [(CORAL, 6, 6), (MUSTARD, 13, 4), ("#3b6ea8", 20, 5), (TEAL, 27, 8), (CREAM, 6, 14), (ROSE, 12, 18)]:
        s.e(x, y + 1, 5, 4, dk(c, 0.3))
        s.e(x, y, 5, 4, c)
    if dirty:
        s.e(10, 11, 13, 9, LAV)
        s.e(13, 13, 8, 5, dk(LAV, 0.25))
        s.p(9, 20, CORAL)
    s.save(name)


def sketchbook(name="sketchbook", color="#33304a"):
    s = S(33, 28)
    s.r(1, 24, 31, 3, PAPER)
    s.bevel(1, 1, 31, 24, color)
    s.r(1, 1, 31, 3, CORAL_D)
    s.r(1, 4, 31, 1, dk(CORAL_D, 0.3))
    s.r(6, 8, 21, 12, CREAM)
    s.l(8, 17, 14, 11, "#7c7365")
    s.l(14, 11, 18, 15, "#7c7365")
    s.l(18, 15, 25, 10, "#7c7365")
    s.e(20, 9, 3, 3, MUSTARD)
    s.save(name)


def rag(name="rag"):
    s = S(28, 22)
    rnd = random.Random(11)
    pts = [(2, 4), (9, 1), (18, 3), (25, 2), (25, 12), (21, 18), (11, 17), (3, 18), (1, 10)]
    s.poly([(x, y + 2) for x, y in pts], "#cfc6b2")
    s.poly(pts, "#efe7d6")
    for c in (CORAL, "#3b6ea8", MUSTARD, TEAL, LAV):
        x, y = rnd.randint(5, 18), rnd.randint(4, 13)
        s.e(x, y, rnd.randint(3, 5), rnd.randint(2, 4), c)
    s.save(name)


def music_box(name, locked=True):
    s = S(36, 31)
    col = "#4e8f9a"
    s.r(1, 18, 34, 11, dk(col, 0.25))
    s.r(1, 18, 34, 1, dk(col, 0.4))
    if locked:
        s.bevel(1, 1, 34, 18, col)
        for x, y in ((8, 6), (27, 6), (8, 13), (27, 13)):
            s.e(x - 2, y - 2, 5, 5, "#f2c6d6")
        s.e(14, 6, 8, 8, "#f2c6d6")
        s.e(16, 8, 4, 4, ROSE)
        s.bevel(15, 20, 6, 6, STEEL)
        s.p(18, 22, OL)
        s.p(18, 23, OL)
    else:
        s.r(1, 1, 34, 18, dk(col, 0.4))
        s.r(4, 3, 28, 14, "#7a2f52")
        s.e(13, 5, 9, 9, "#d6b45a")
        s.p(16, 6, "#f6e3a8")
        s.r(17, 9, 2, 6, CREAM)
    s.save(name)


def bottle(name, color="#9cc5a1"):
    s = S(16, 32)
    s.bevel(5, 1, 6, 5, "#5a4632")
    s.r(6, 6, 4, 3, lt(color, 0.3))
    s.poly([(4, 9), (11, 9), (14, 13), (14, 28), (1, 28), (1, 13)], color)
    s.e(1, 26, 14, 5, dk(color, 0.3))
    s.r(3, 14, 10, 8, CREAM)
    s.text_lines(4, 16, 7, 3, "#8a7f6c", seed=9)
    s.r(2, 12, 2, 14, lt(color, 0.45))
    s.save(name)


def water_jar(name, dirty=False):
    s = S(24, 28)
    water = "#7c6aa8" if dirty else "#bfe6f0"
    s.cyl(2, 3, 20, 18, "#dff3f8", side=water, rim="#eef9fc", inner=water)
    s.r(4, 9, 2, 12, (255, 255, 255, 150))
    if dirty:
        s.e(6, 5, 6, 2, lt(water, 0.3))
    s.save(name)


def charcoal(name="charcoal"):
    s = S(26, 10)
    for i, y in enumerate((1, 4)):
        s.r(2 + i * 3, y + 3, 20, 1, (0, 0, 0, 80))
        s.bevel(2 + i * 3, y, 20, 3, "#3a3640")
    s.save(name)


def palette_knife(name="palette_knife"):
    s = S(36, 9)
    s.r(2, 5, 14, 2, dk(WOOD_D, 0.4))
    s.bevel(1, 3, 14, 3, WOOD_D)
    s.r(15, 4, 4, 1, STEEL)
    s.poly([(19, 2), (33, 3), (34, 5), (19, 6)], STEEL)
    s.l(20, 3, 32, 4, "#ffffff")
    s.save(name)


def clay_figure(name="clay_figure"):
    s = S(20, 26)
    c = "#d98e6a"
    s.e(2, 21, 16, 4, (0, 0, 0, 70))
    s.e(3, 10, 14, 13, c)
    s.e(5, 2, 10, 10, c)
    s.r(5, 12, 10, 1, lt(c, 0.3))
    s.p(8, 6, dk(c, 0.5))
    s.p(12, 6, dk(c, 0.5))
    s.l(6, 16, 10, 18, dk(c, 0.25))
    s.save(name)


def canvas_small(name="canvas_small"):
    s = S(30, 25)
    s.r(1, 21, 28, 3, dk(WOOD, 0.3))
    s.bevel(1, 1, 28, 21, WOOD)
    s.r(3, 3, 24, 17, "#f8f0de")
    s.r(3, 3, 24, 8, "#9fd0e0")
    s.e(18, 4, 5, 5, YELLOW)
    s.poly([(3, 15), (11, 9), (17, 14), (27, 10), (27, 20), (3, 20)], "#6fbf87")
    s.save(name)


def tape_roll(name="masking_tape"):
    s = S(22, 18)
    s.e(1, 5, 20, 12, "#c9b48a")
    s.e(1, 2, 20, 12, "#efe0b8")
    s.d.ellipse([6, 5, 15, 10], fill=(0, 0, 0, 0))
    s.ering(5, 4, 12, 8, "#d8c79e")
    s.save(name)


def sponge(name="sponge"):
    s = S(22, 14)
    s.slab(1, 1, 20, 7, 4, YELLOW, front=MUSTARD_D)
    rnd = random.Random(3)
    for _ in range(10):
        s.p(rnd.randint(2, 19), rnd.randint(2, 7), MUSTARD)
    s.save(name)


def paper_roll(name="paper_roll"):
    s = S(38, 13)
    s.r(2, 2, 32, 9, "#f6efe0")
    s.r(2, 2, 32, 2, "#fffaf0")
    s.r(2, 9, 32, 2, CREAM_D)
    s.e(31, 2, 6, 9, CREAM_D)
    s.e(32, 4, 4, 5, "#d6ccb7")
    s.r(16, 2, 3, 9, CORAL)
    s.save(name)


def art_mag(name="art_magazine"):
    magazine(name, LAV, CORAL, seed=3)


# --- level 3: modern desk ---------------------------------------------------

def highlighter(name, color="#e8e04a"):
    s = S(31, 10)
    s.r(2, 7, 27, 2, dk("#3a3f47", 0.4))
    s.bevel(1, 1, 8, 7, dk(color, 0.15))
    s.bevel(9, 1, 16, 7, "#3a3f47")
    s.r(10, 2, 14, 1, "#5a616b")
    s.poly([(25, 2), (28, 3), (28, 5), (25, 6)], color)
    s.r(11, 4, 10, 2, color)
    s.save(name)


def manuscript(name="manuscript"):
    s = S(34, 43)
    for i, off in enumerate((3, 2, 0)):
        s.r(1 + off, 37 + off, 30, 2, CREAM_D)
        s.bevel(1 + off, 1 + off, 30, 36, "#fbf6ea" if i == 2 else "#ece4d2", 0.06)
    s.r(5, 5, 20, 2, "#3a3a48")
    s.text_lines(5, 10, 22, 9, "#b4ac9c", gap=3, seed=12)
    s.r(25, 1, 3, 9, CORAL_D)
    s.p(26, 10, CORAL_D)
    s.save(name)


def can(name="can", color=TEAL):
    s = S(16, 26)
    s.cyl(1, 1, 14, 18, "#d6dae0", side=color, rim="#e8ecf0", inner="#c9ced6")
    s.r(5, 2, 4, 2, "#8a9099")
    s.r(1, 10, 14, 4, CREAM)
    s.r(3, 11, 6, 2, color)
    s.save(name)


def sticky(name, color):
    s = S(18, 19)
    s.r(2, 16, 15, 2, dk(color, 0.3))
    s.bevel(1, 1, 16, 16, color, 0.1)
    s.r(1, 1, 16, 3, dk(color, 0.08))
    s.text_lines(3, 6, 11, 4, dk(color, 0.45), gap=2, seed=sum(map(ord, name)))
    s.clear(16, 16)
    s.p(15, 15, dk(color, 0.25))
    s.save(name)


def headphones(name="headphones", color="#3a3f4a", pad=CORAL):
    s = S(35, 28)
    s.d.arc([3, 1, 31, 28], 180, 360, fill=C(color), width=3)
    s.bevel(1, 12, 8, 13, color)
    s.bevel(26, 12, 8, 13, color)
    s.r(3, 15, 4, 7, pad)
    s.r(28, 15, 4, 7, pad)
    s.save(name)


def envelope(name, color="#e3ecf6", band=NAVY_M):
    s = S(36, 25)
    s.r(1, 22, 34, 2, dk(color, 0.3))
    s.bevel(1, 1, 34, 22, color, 0.1)
    s.l(1, 1, 17, 12, dk(color, 0.2))
    s.l(34, 1, 18, 12, dk(color, 0.2))
    s.r(1, 19, 34, 2, band)
    s.r(5, 14, 12, 1, dk(color, 0.35))
    s.r(5, 16, 9, 1, dk(color, 0.35))
    s.save(name)


def cassette(name="cassette"):
    s = S(30, 22)
    s.slab(1, 1, 28, 16, 3, "#3a3f4a")
    s.bevel(4, 3, 22, 9, CREAM, 0.1)
    s.r(5, 4, 20, 2, CORAL)
    s.e(7, 7, 4, 4, OL)
    s.e(19, 7, 4, 4, OL)
    s.r(9, 13, 12, 3, "#5a616b")
    s.save(name)


def phone(name="phone"):
    s = S(18, 32)
    s.slab(1, 1, 16, 27, 2, "#2a2f3a")
    s.r(3, 3, 12, 22, NAVY_M)
    s.r(4, 5, 10, 3, TEAL)
    s.r(4, 10, 4, 4, CORAL)
    s.r(9, 10, 4, 4, MUSTARD)
    s.r(4, 15, 4, 4, LAV_L)
    s.p(4, 4, "#ffffff")
    s.save(name)


def water_bottle(name="water_bottle", color=TEAL):
    s = S(16, 36)
    s.cyl(2, 6, 12, 24, color, side=color)
    s.cyl(4, 1, 8, 5, "#3a3f4a", side="#3a3f4a")
    s.r(2, 16, 12, 5, CREAM)
    s.r(4, 10, 2, 18, lt(color, 0.4))
    s.save(name)


def snack(name="snack_wrapper"):
    s = S(24, 16)
    s.poly([(2, 3), (6, 1), (20, 2), (23, 6), (21, 13), (4, 14), (1, 9)], ROSE)
    s.poly([(5, 4), (18, 4), (19, 10), (6, 11)], lt(ROSE, 0.35))
    s.r(8, 6, 8, 2, CREAM)
    s.save(name)


def polaroid(name, tone=TEAL):
    s = S(22, 26)
    s.r(1, 23, 20, 2, CREAM_D)
    s.bevel(1, 1, 20, 23, "#fdfbf6", 0.06)
    s.r(3, 3, 16, 14, tone)
    s.e(9, 6, 6, 6, lt(tone, 0.5))
    s.r(3, 13, 16, 4, dk(tone, 0.25))
    s.save(name)


def earbuds(name="earbuds"):
    s = S(20, 15)
    s.e(1, 3, 18, 11, "#d9dde6")
    s.e(1, 1, 18, 11, "#fbfcfe")
    s.l(2, 7, 17, 7, "#c9ced6")
    s.p(10, 9, TEAL)
    s.save(name)


def tea_bag(name="tea_bag"):
    s = S(16, 18)
    s.r(2, 6, 12, 10, "#c79a6a")
    s.r(2, 6, 12, 1, lt("#c79a6a", 0.3))
    s.l(8, 6, 8, 2, "#efe7d6")
    s.bevel(5, 0, 6, 3, CORAL)
    s.save(name)


def keychain(name="keychain"):
    s = S(22, 18)
    s.ering(1, 1, 9, 9, STEEL, 2)
    s.r(8, 7, 3, 2, STEEL)
    s.e(10, 6, 11, 11, MUSTARD)
    s.pattern(12, 8, [".#.#.", "#####", "#####", ".###.", "..#.."], CORAL)
    s.save(name)


def lip_balm(name="lip_balm"):
    s = S(10, 22)
    s.cyl(1, 1, 8, 16, ROSE, side=ROSE)
    s.r(1, 12, 8, 6, CREAM)
    s.save(name)


def desk_calendar(name="desk_calendar"):
    s = S(30, 26)
    s.poly([(2, 24), (28, 24), (25, 6), (5, 6)], dk(NAVY_M, 0.2))
    s.bevel(5, 2, 20, 20, CREAM, 0.08)
    s.r(5, 2, 20, 5, CORAL)
    for i in range(3):
        s.e(8 + i * 6, 1, 2, 3, STEEL)
    s.text_lines(8, 10, 14, 4, "#b8ad99", gap=3, seed=13)
    s.r(15, 12, 3, 3, TEAL)
    s.save(name)


def mini_notebook(name="mini_notebook", color=MUSTARD):
    s = S(20, 25)
    s.r(1, 21, 18, 3, PAPER)
    s.bevel(1, 1, 18, 21, color)
    s.r(15, 1, 2, 21, CORAL)
    s.save(name)


def final_letter(name="final_letter"):
    s = S(30, 38)
    s.r(1, 35, 28, 2, CREAM_D)
    s.bevel(1, 1, 28, 35, "#fbf1de", 0.08)
    s.text_lines(4, 5, 21, 9, "#8c7a64", gap=3, seed=21)
    s.e(18, 27, 7, 6, CORAL_D)
    s.p(20, 28, lt(CORAL_D, 0.5))
    s.save(name)


# ============================================================================
# DECOR, ZONES, ROOM
# ============================================================================

def typewriter(name="typewriter"):
    s = S(104, 84)
    s.bevel(30, 1, 44, 18, "#fbf6ea", 0.06)
    s.text_lines(33, 4, 36, 5, "#a39a88", gap=2, seed=13)
    s.bevel(14, 15, 76, 9, "#23283a")
    s.bevel(8, 16, 7, 7, BRASS)
    s.bevel(89, 16, 7, 7, BRASS)
    body = "#3f6b7a"
    s.poly([(10, 24), (94, 24), (101, 62), (3, 62)], body)
    s.r(10, 24, 85, 2, lt(body, 0.25))
    s.r(3, 62, 98, 18, dk(body, 0.25))                 # front face
    s.r(3, 62, 98, 2, dk(body, 0.4))
    s.r(40, 68, 24, 6, BRASS)
    s.r(42, 69, 20, 1, lt(BRASS, 0.4))
    s.e(36, 26, 32, 14, dk(body, 0.25))
    for i in range(9):
        a = math.pi + i * math.pi / 8
        s.l(52, 38, 52 + math.cos(a) * 14, 38 + math.sin(a) * 6, "#a9b4bd")
    s.bevel(44, 35, 16, 4, BRASS)
    rows = [(42, 11, 18), (49, 10, 22), (56, 9, 26)]
    for (y, n, x0) in rows:
        for k in range(n):
            x = x0 + k * 7
            s.e(x - 1, y, 7, 6, "#1c2125")
            s.e(x, y, 5, 5, CREAM)
            s.p(x + 1, y + 1, "#ffffff")
    s.save(name)


def lamp(name="lamp", shade="#2ba57a"):
    """Banker's lamp, 3/4: oval brass base, two-armed stem, half-cylinder green shade."""
    s = S(60, 58)
    s.e(6, 46, 48, 11, (0, 0, 0, 70))
    s.e(8, 42, 44, 12, MUSTARD_D)
    s.e(8, 40, 44, 12, BRASS)
    s.e(12, 42, 18, 5, lt(BRASS, 0.35))
    for x in (18, 40):
        s.r(x, 20, 3, 23, MUSTARD_D)
        s.r(x, 20, 1, 23, lt(BRASS, 0.4))
    s.r(27, 34, 6, 8, MUSTARD_D)
    s.e(25, 30, 10, 6, BRASS)
    s.e(4, 14, 52, 12, YELLOW)                       # underside of the shade (light)
    s.e(5, 15, 50, 9, lt(YELLOW, 0.45))
    s.poly([(4, 19), (8, 6), (52, 6), (56, 19)], shade)
    s.e(8, 2, 44, 9, lt(shade, 0.15))
    s.poly([(10, 8), (14, 5), (48, 5), (50, 8)], lt(shade, 0.4))
    s.r(16, 9, 26, 1, lt(shade, 0.6))
    s.r(4, 18, 52, 2, dk(shade, 0.3))
    s.e(28, 0, 5, 4, BRASS)
    s.save(name)


def modern_lamp(name="modern_lamp"):
    s = S(40, 62)
    s.e(4, 52, 32, 9, (0, 0, 0, 70))
    s.cyl(8, 48, 24, 5, NAVY_M, side=NAVY)
    s.l(20, 50, 14, 22, MUSTARD, 3)
    s.l(14, 22, 26, 8, MUSTARD, 3)
    s.poly([(18, 2), (36, 6), (32, 18), (16, 12)], CORAL)
    s.poly([(18, 2), (36, 6), (35, 8), (18, 4)], lt(CORAL, 0.35))
    s.e(24, 12, 8, 6, YELLOW)
    s.save(name)


def pen_cup(name="pen_cup", color=NAVY_M):
    s = S(36, 42)
    s.cyl(2, 2, 32, 26, color, side=color, rim=lt(color, 0.25), inner="#141a2e")
    s.r(4, 22, 28, 3, MUSTARD)
    s.r(4, 22, 28, 1, lt(MUSTARD, 0.4))
    s.save(name)


def jar_zone(name="jar"):
    s = S(36, 42)
    s.cyl(2, 2, 32, 26, "#cfeaf2", side="#b9e2ec", rim="#eaf8fc", inner="#8fc7cf")
    s.r(5, 12, 3, 18, (255, 255, 255, 150))
    s.save(name)


def shelf(name="shelf", color=WOOD_D):
    s = S(116, 46)
    s.slab(5, 26, 106, 10, 8, color)
    for bx in (1, 109):
        s.r(bx, 4, 6, 34, "#4a5068")
        s.r(bx, 4, 6, 2, "#7a829a")
        s.r(bx + 1, 6, 1, 30, "#6a7290")
    s.save(name)


def rack(name="rack"):
    shelf(name, "#7a5a4a")


def tray(name="tray", color=NAVY_M):
    s = S(64, 76)
    s.slab(1, 1, 62, 62, 10, color)
    s.r(5, 5, 54, 54, lt(color, 0.22))
    s.r(5, 5, 54, 3, dk(color, 0.15))
    s.r(5, 5, 2, 54, dk(color, 0.08))
    s.r(24, 66, 16, 3, MUSTARD)
    s.save(name)


def paint_box(name="paint_box"):
    s = S(64, 76)
    s.slab(1, 1, 62, 62, 10, WOOD)
    for y in range(5, 58, 18):
        s.r(5, y, 54, 15, dk(WOOD, 0.35))
        s.r(5, y, 54, 2, dk(WOOD, 0.5))
    s.save(name)


def folder(name="folder"):
    s = S(64, 76)
    s.r(1, 66, 62, 6, dk(TEAL, 0.35))
    s.bevel(1, 6, 62, 62, TEAL_D)
    s.bevel(1, 1, 24, 7, TEAL_D)
    s.r(5, 11, 54, 52, CREAM)
    s.r(5, 11, 54, 3, CREAM_D)
    s.r(27, 66, 10, 3, MUSTARD)
    s.save(name)


def board(name="board"):
    s = S(82, 62)
    s.r(4, 52, 74, 8, dk(WOOD_D, 0.3))
    s.bevel(1, 1, 80, 54, WOOD_D)
    s.r(4, 4, 74, 48, "#d2a87a")
    rnd = random.Random(14)
    for _ in range(70):
        s.p(rnd.randint(5, 76), rnd.randint(5, 50), "#b88e60")
    for (x, y, c) in ((12, 10, CORAL), (64, 12, TEAL), (40, 44, MUSTARD)):
        s.e(x, y, 4, 4, c)
    s.save(name)


def coaster(name="coaster"):
    s = S(36, 22)
    s.e(1, 5, 34, 16, dk("#c49a6c", 0.35))
    s.e(1, 2, 34, 16, "#d2a87a")
    s.ering(5, 4, 26, 12, "#b88e60")
    rnd = random.Random(3)
    for _ in range(20):
        a = rnd.random() * math.tau
        rr = rnd.random()
        s.p(18 + math.cos(a) * rr * 13, 10 + math.sin(a) * rr * 6, "#a87e52")
    s.save(name)


def figurine_riser(name="riser"):
    s = S(84, 34)
    s.slab(1, 10, 82, 10, 6, CREAM)
    s.slab(12, 1, 60, 9, 6, lt(CREAM, 0.2))
    s.r(1, 26, 82, 2, CORAL)
    s.save(name)


def magazine_basket(name="basket"):
    s = S(70, 46)
    c = "#c99a5e"
    s.r(1, 14, 68, 30, dk(c, 0.15))
    for x in range(3, 68, 6):
        s.r(x, 14, 3, 30, c)
    for y in range(18, 44, 6):
        s.r(1, y, 68, 2, lt(c, 0.2))
    s.e(1, 8, 68, 14, dk(c, 0.45))
    s.ering(1, 8, 68, 14, lt(c, 0.25), 2)
    s.save(name)


def candle_tray(name="candle_plate"):
    s = S(42, 22)
    s.e(1, 6, 40, 15, dk(BRASS, 0.35))
    s.e(1, 3, 40, 15, BRASS)
    s.e(5, 5, 32, 10, lt(BRASS, 0.25))
    s.save(name)


def canvas_decor(name="easel_canvas"):
    s = S(96, 74)
    s.r(4, 66, 88, 6, dk(WOOD, 0.4))
    s.bevel(1, 1, 94, 68, WOOD)
    s.r(5, 5, 86, 60, "#fbf3e2")
    s.r(5, 5, 86, 30, "#9fd0e0")
    s.e(60, 10, 14, 14, YELLOW)
    s.poly([(5, 44), (30, 26), (52, 40), (70, 30), (91, 42), (91, 65), (5, 65)], "#6fbf87")
    s.poly([(5, 52), (40, 44), (91, 54), (91, 65), (5, 65)], "#3f8f6a")
    s.e(18, 48, 10, 6, CORAL)
    s.save(name)


def laptop(name="laptop"):
    s = S(100, 70)
    s.bevel(5, 1, 90, 34, "#3a3f4a")
    s.r(9, 4, 82, 28, NAVY_D)
    s.r(12, 7, 50, 2, TEAL)
    s.text_lines(12, 12, 60, 7, "#6f8ab0", gap=3, seed=15)
    s.r(70, 10, 16, 14, LAV)
    s.slab(1, 35, 98, 28, 5, "#c3c9d6")
    for row in range(3):
        for k in range(14):
            s.r(9 + k * 6 + row, 39 + row * 6, 5, 4, "#8f96a8")
    s.r(36, 57, 28, 5, "#aab1c0")
    s.save(name)


def plant_big(name="plant"):
    s = S(48, 56)
    s.cyl(10, 30, 28, 18, CORAL, side=CORAL, inner="#6b4a2a")
    rnd = random.Random(16)
    for i in range(10):
        a = -math.pi + i * math.pi / 9 + rnd.uniform(-0.15, 0.15)
        cx, cy = 24 + math.cos(a) * 16, 26 + math.sin(a) * 18
        s.l(24, 30, cx, cy, "#2f7a52", 2)
        s.e(cx - 6, cy - 4, 12, 8, "#4fae6c" if i % 2 else "#6fcf87")
        s.p(cx - 2, cy - 2, lt("#6fcf87", 0.4))
    s.save(name)


def drawer_front(name, color=WOOD_D, knob=BRASS, open_=False, locked=False):
    w, h = 94, 24
    s = S(w, h + (8 if open_ else 0))
    y = 0
    if open_:
        s.r(4, 0, w - 8, 9, "#2a1a20")
        s.r(4, 0, w - 8, 2, "#3a2630")
        y = 8
    s.bevel(1, y + 1, w - 2, h - 2, color, 0.2)
    s.r(4, y + 3, w - 8, 1, lt(color, 0.15))
    s.r(4, y + h - 5, w - 8, 1, dk(color, 0.15))
    s.bevel(w // 2 - 10, y + 9, 20, 5, knob)
    s.r(w // 2 - 9, y + 10, 18, 1, lt(knob, 0.45))
    if locked:
        s.bevel(w // 2 - 3, y + 15, 6, 6, STEEL)
        s.p(w // 2, y + 17, OL)
        s.p(w // 2, y + 18, OL)
    s.save(name)


def room(name, wall=LAV, wall_dark=None, desk=WOOD, floor=INDIGO, theme="classic"):
    """Whole scene: wall, floor and the 3/4 desk (drawers are separate objects)."""
    W, H = 534, 300
    s = S(W, H)
    wall_dark = wall_dark or dk(wall, 0.25)
    s.r(0, 0, W, 150, wall)
    rnd = random.Random(sum(map(ord, theme)))
    # wall pattern
    if theme == "classic":
        for x in range(0, W, 14):
            s.r(x, 0, 1, 150, lt(wall, 0.08))
            for y in range(6, 150, 14):
                s.p(x + 7, y, lt(wall, 0.18))
    elif theme == "atelier":
        for y in range(0, 150, 10):
            s.r(0, y, W, 1, lt(wall, 0.06))
    else:
        for _ in range(60):
            s.p(rnd.randint(0, W), rnd.randint(0, 145), lt(wall, 0.15))
    s.r(0, 140, W, 10, wall_dark)
    s.r(0, 140, W, 1, lt(wall, 0.2))
    s.r(0, 150, W, H - 150, floor)
    for y in range(158, H, 12):
        s.r(0, y, W, 1, dk(floor, 0.2))
        x = rnd.randint(0, W)
        s.r(x, y, 1, 12, dk(floor, 0.25))
    # wall decorations (the band visible above the back edge of the desk: y 0..44)
    if theme == "classic":
        _window(s, 300, 2, 64, 38)
        _frame(s, 400, 6, 22, 26, CORAL, TEAL)
        _frame(s, 432, 12, 16, 18, MUSTARD, LAV_L)
    elif theme == "atelier":
        _window(s, 160, 2, 64, 38)
        _frame(s, 250, 5, 30, 24, TEAL, CORAL)
        _frame(s, 300, 9, 18, 22, MUSTARD, ROSE)
        _frame(s, 340, 4, 26, 30, CORAL, YELLOW)
        _frame(s, 390, 8, 22, 18, LAV_L, TEAL)
    elif theme == "darkroom":
        glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        gd = ImageDraw.Draw(glow)
        for i in range(5):
            g = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ImageDraw.Draw(g).ellipse([150 - i * 18, -30 - i * 8, 270 + i * 18, 50 + i * 10], fill=(232, 90, 90, 22))
            glow = Image.alpha_composite(glow, g)
        s.im.alpha_composite(glow)
        s.l(220, 10, 430, 14, "#d8d0c0")
        for k, x in enumerate((240, 285, 330, 375, 410)):
            s.r(x, 11, 2, 4, MUSTARD)
            s.r(x - 8, 15, 18, 14, "#e8e8e8" if k % 2 else "#cfcfcf")
            s.r(x - 6, 17, 14, 8, "#8a8a8a")
    elif theme == "office":
        s.r(0, 100, W, 40, dk(wall, 0.2))
        for x in range(0, W, 24):
            s.r(x, 100, 2, 40, dk(wall, 0.32))
        _frame(s, 250, 4, 60, 34, WOOD_D, "#e8dcb8")
        s.e(262, 10, 14, 8, "#6fbf87")
        s.e(282, 18, 18, 10, "#6fbf87")
        s.e(436, 6, 24, 24, CREAM)
        s.ering(436, 6, 24, 24, WOOD_D, 2)
        s.l(448, 18, 448, 10, OL)
        s.l(448, 18, 454, 18, OL)
        _window(s, 330, 2, 64, 38)
    elif theme == "kids":
        for (cx, cy) in ((120, 14), (300, 22), (470, 10)):
            s.e(cx, cy, 30, 12, "#fff6fa")
            s.e(cx + 10, cy - 6, 20, 14, "#fff6fa")
        for _ in range(26):
            x, y = rnd.randint(0, W), rnd.randint(0, 130)
            s.p(x, y, YELLOW)
        _frame(s, 210, 6, 26, 22, MUSTARD, "#bfe6a8")
        _frame(s, 380, 8, 22, 26, TEAL, "#ffd6e0")
        _window(s, 290, 2, 64, 38)
    elif theme == "mine":
        _window(s, 230, 2, 70, 38)
        for i in range(30):
            x = 60 + i * 13
            yy = 6 + int(5 * math.sin(i * 0.6))
            s.p(x, yy, "#4a4060")
            s.e(x - 1, yy + 1, 3, 3, [YELLOW, CORAL, TEAL, ROSE, LAV_L][i % 5])
        _frame(s, 340, 8, 24, 30, CORAL, YELLOW)
        _frame(s, 380, 12, 20, 22, TEAL, CREAM)
        _frame(s, 160, 10, 22, 26, MUSTARD, LAV_L)
    else:
        _window(s, 340, 2, 70, 38)
        for i in range(22):                           # string lights
            x = 150 + i * 8
            yy = 8 + int(4 * math.sin(i * 0.7))
            s.p(x, yy, "#4a4060")
            s.e(x - 1, yy + 1, 3, 3, [YELLOW, CORAL, TEAL, ROSE][i % 4])
        _frame(s, 440, 6, 20, 28, CORAL, NAVY_M)
    # desk top (trapezoid)
    top = [(52, 44), (412, 44), (436, 232), (28, 232)]
    s.poly(top, desk)
    # wood grain: lines slanted to follow the trapezoid
    for i in range(1, 6):
        t = i / 6.0
        y = int(44 + (232 - 44) * t)
        xl = int(52 + (28 - 52) * t)
        xr = int(412 + (436 - 412) * t)
        s.r(xl, y, xr - xl, 1, dk(desk, 0.18))
        s.r(xl, y + 1, xr - xl, 1, lt(desk, 0.1))
    for _ in range(160):
        t = rnd.random()
        y = int(44 + (232 - 44) * t) + 2
        xl = int(52 + (28 - 52) * t) + 4
        xr = int(412 + (436 - 412) * t) - 4
        x = rnd.randint(xl, max(xl, xr - 40))
        ln = rnd.randint(8, 40)
        s.r(x, y, min(ln, xr - x), 1, dk(desk, 0.07) if rnd.random() < 0.6 else lt(desk, 0.08))
    if theme == "atelier":
        for _ in range(30):
            t = rnd.random()
            y = int(48 + (228 - 48) * t)
            xl = int(52 + (28 - 52) * t) + 8
            xr = int(412 + (436 - 412) * t) - 8
            s.e(rnd.randint(xl, xr), y, rnd.randint(2, 5), rnd.randint(1, 3), rnd.choice([CORAL, TEAL, MUSTARD, LAV_L, ROSE, CREAM]))
    s.l(52, 44, 412, 44, lt(desk, 0.25))
    s.l(52, 45, 412, 45, lt(desk, 0.12))
    s.l(52, 44, 28, 232, lt(desk, 0.12))
    s.l(412, 44, 436, 232, dk(desk, 0.15))
    # front face and legs
    front = dk(desk, 0.3)
    s.r(28, 232, 409, 32, front)
    s.r(28, 232, 409, 2, lt(desk, 0.15))
    s.r(28, 262, 409, 2, dk(front, 0.3))
    for x in (34, 418):
        s.r(x, 264, 14, 36, dk(front, 0.15))
        s.r(x, 264, 3, 36, lt(front, 0.1))
    s.r(48, 264, 370, 4, (0, 0, 0, 60))
    # outline (desk only)
    for (a, b) in ((top[0], top[1]), (top[1], top[2]), (top[3], top[0])):
        s.l(a[0], a[1] - 1 if a[1] == b[1] else a[1], b[0], b[1] - 1 if a[1] == b[1] else b[1], OL)
    s.l(27, 232, 27, 264, OL)
    s.l(437, 232, 437, 264, OL)
    s.l(27, 264, 437, 264, OL)
    s.save(name, ol=False)


def _window(s, x, y, w, h):
    s.r(x - 2, y - 2, w + 4, h + 4, WOOD_D)
    s.r(x, y, w, h, NAVY_D)
    rnd = random.Random(x)
    for _ in range(14):
        s.p(rnd.randint(x + 1, x + w - 2), rnd.randint(y + 1, y + h - 2), CREAM)
    s.e(x + w - 16, y + 4, 10, 10, YELLOW)
    s.e(x + w - 13, y + 3, 9, 9, NAVY_D)
    s.r(x + w // 2, y, 2, h, WOOD_D)
    s.r(x, y + h // 2, w, 2, WOOD_D)
    s.r(x - 4, y + h + 1, w + 8, 3, lt(WOOD_D, 0.2))


def _frame(s, x, y, w, h, frame, art):
    s.r(x, y, w, h, frame)
    s.r(x, y, w, 1, lt(frame, 0.3))
    s.r(x + 2, y + 2, w - 4, h - 4, art)
    s.e(x + 3, y + h // 2, w - 6, h // 2 - 2, lt(art, 0.3))
    s.r(x, y + h, w, 1, (0, 0, 0, 80))


def drawer_interior(name, color=WOOD_D):
    """Drawer close-up: top-down view of the inside (separate screen)."""
    W, H = 300, 170
    s = S(W, H)
    s.r(0, 0, W, H, dk(color, 0.25))
    s.r(8, 8, W - 16, H - 16, dk(color, 0.45))
    s.r(8, 8, W - 16, 6, dk(color, 0.6))
    s.r(8, 8, 4, H - 16, dk(color, 0.55))
    rnd = random.Random(5)
    for _ in range(40):
        x, y = rnd.randint(14, W - 40), rnd.randint(16, H - 14)
        s.r(x, y, rnd.randint(10, 40), 1, dk(color, 0.38))
    s.r(0, H - 18, W, 18, color)
    s.r(0, H - 18, W, 2, lt(color, 0.2))
    s.bevel(W // 2 - 20, H - 12, 40, 6, BRASS)
    s.save(name, ol=False)


def organizer(name, cells, w=164, h=86, color=CREAM):
    """Drawer organizer: cells (x, y, w, h) in 1x coordinates."""
    s = S(w, h)
    s.r(0, 0, w, h, dk(color, 0.25))
    s.r(1, 1, w - 2, h - 2, color)
    for (x, y, cw, ch) in cells:
        s.r(x, y, cw, ch, dk(color, 0.32))
        s.r(x, y, cw, 3, dk(color, 0.45))
        s.r(x, y, 2, ch, dk(color, 0.4))
    s.save(name, ol=True)


def false_bottom(name="false_bottom", color=WOOD_D):
    s = S(46, 22)
    s.bevel(1, 1, 44, 20, dk(color, 0.2), 0.15)
    s.r(4, 4, 38, 1, dk(color, 0.35))
    s.e(19, 8, 8, 6, dk(color, 0.55))
    s.save(name)


# ============================================================================
# TOOLS, BADGES, UI
# ============================================================================

def tool_trash(name="tool_trash"):
    s = S(28, 30)
    m = "#b9c3d6"
    s.e(4, 25, 20, 4, (0, 0, 0, 60))
    s.bevel(3, 4, 22, 3, lt(m, 0.15))
    s.bevel(10, 1, 8, 3, m)
    s.poly([(4, 8), (23, 8), (21, 27), (6, 27)], m)
    s.r(4, 8, 20, 1, lt(m, 0.35))
    for x in (9, 14, 19):
        s.l(x, 11, x + (-1 if x < 14 else (1 if x > 14 else 0)), 24, dk(m, 0.3))
    s.r(7, 9, 1, 16, lt(m, 0.45))
    s.save(name)


def tool_clean(name="tool_clean"):
    s = S(28, 30)
    b = TEAL
    s.bevel(7, 1, 8, 4, "#eef3f8")
    s.r(15, 2, 6, 2, "#eef3f8")
    s.r(8, 5, 6, 4, "#3a3f4a")
    s.poly([(6, 9), (16, 9), (19, 14), (19, 28), (3, 28), (3, 14)], b)
    s.r(5, 15, 12, 7, "#e9fbf8")
    s.r(4, 13, 2, 12, lt(b, 0.45))
    for (x, y) in ((23, 4), (22, 10), (25, 8)):
        s.p(x, y, "#ffffff")
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            s.p(x + dx, y + dy, "#c6f4ee")
    s.save(name)


def tool_archive(name="tool_archive"):
    s = S(28, 30)
    k = MUSTARD
    s.poly([(3, 13), (25, 13), (25, 28), (3, 28)], k)
    s.r(3, 13, 22, 1, dk(k, 0.35))
    s.bevel(10, 16, 8, 4, CREAM)
    s.r(11, 17, 6, 1, dk(CREAM, 0.3))
    s.r(22, 14, 2, 13, dk(k, 0.18))
    s.save(name)


def archive_lid(name="archive_lid"):
    s = S(28, 9)
    s.bevel(1, 1, 26, 7, lt(MUSTARD, 0.2))
    s.save(name)


GLYPHS = {
    "careless": ["..###..", "#######", ".#####.", ".#.#.#.", ".#.#.#.", ".#.#.#.", "..###.."],
    "regret": ["...#...", "..##...", ".######", "..##..#", "...#..#", "......#", "..####."],
    "detective": [".###...", "#...#..", "#...#..", "#...#..", ".####..", "....##.", ".....##"],
    "nostalgic": [".##.##.", "#######", "#######", ".#####.", "..###..", "...#...", "......."],
    "perfectionist": ["...#...", "..###..", "#######", ".#####.", "..###..", ".##.##.", "#.....#"],
    "stamp_collector": ["#.#.#.#", ".......", "#.###.#", "..###..", "#.###.#", ".......", "#.#.#.#"],
    "daring_collector": ["...#...", "..##...", "..###..", ".####..", ".#####.", "##.####", ".#####."],
    "clean_slate": ["#####..", "#...##.", "#.....#", "#.###.#", "#.....#", "#.###.#", "#######"],
    "reunited": ["###.###", "#.#.#.#", "###.###", ".......", "###.###", "#.#.#.#", "###.###"],
    "last_letter": ["#######", "##...##", "#.#.#.#", "#..#..#", "#.....#", "#######", "......."],
    "master_organizer": ["#######", "#..#..#", "#..#..#", "#######", "#..#..#", "#..#..#", "#######"],
    "hidden_compartment": ["#######", "#.....#", "#.###.#", "#.#.#.#", "#.###.#", "#.....#", "#######"],
    "figurine_lover": ["..###..", ".#####.", "..###..", "...#...", ".#####.", "#######", "#######"],
    "locked": ["..###..", ".#...#.", ".....#.", "....#..", "...#...", ".......", "...#..."],
}

BADGE_COLORS = {
    "careless": LAV, "regret": NAVY_M, "detective": TEAL_D, "nostalgic": ROSE,
    "perfectionist": MUSTARD_D, "stamp_collector": "#4fae6c", "daring_collector": CORAL_D, "clean_slate": TEAL,
    "reunited": "#b5657a", "last_letter": "#7a5c9e", "master_organizer": "#3d8fb8", "hidden_compartment": "#8a5a3a",
    "figurine_lover": "#c46aa0", "locked": "#8a8198",
}


def medal(key):
    col = BADGE_COLORS[key]
    s = S(26, 32)
    s.poly([(5, 1), (11, 1), (13, 11), (9, 13)], CORAL)
    s.poly([(15, 1), (21, 1), (17, 13), (13, 11)], TEAL)
    s.r(5, 1, 6, 1, lt(CORAL, 0.35))
    s.r(15, 1, 6, 1, lt(TEAL, 0.35))
    s.e(1, 8, 24, 24, MUSTARD_D)
    s.e(2, 9, 22, 22, YELLOW)
    s.e(4, 11, 18, 18, col)
    s.e(5, 12, 16, 16, lt(col, 0.12))
    s.pattern(10, 16, GLYPHS[key], CREAM)
    s.p(6, 14, lt(col, 0.6))
    s.p(7, 13, lt(col, 0.6))
    s.p(4, 12, "#fff6d6")
    s.save("badge_" + key)


def ui_box(name, fill, edge=OL, hl=None, shade=None, w=24, h=24, bottom=3, radius=True):
    s = S(w, h)
    s.r(1, 1, w - 2, h - 2, fill)
    s.r(2, 1, w - 4, 1, hl or lt(fill, 0.3))
    s.r(2, 2, w - 4, 1, hl or lt(fill, 0.15))
    s.r(1, h - 1 - bottom, w - 2, bottom, shade or dk(fill, 0.22))
    s.r(1, 2, 1, h - 4, lt(fill, 0.12))
    if radius:
        for (x, y) in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
            s.clear(x, y)
    s.outline(edge)
    s.im = s.im.resize((w * 3, h * 3), Image.NEAREST)
    s.im.save(os.path.join(OUT, name + ".png"))
    SHEET.append((name, s.im))


def ui_paper(name="ui_card"):
    s = S(16, 16)
    s.r(1, 1, 14, 14, "#fffaf0")
    s.r(1, 12, 14, 2, CREAM_D)
    for (x, y) in ((1, 1), (14, 1), (1, 14), (14, 14)):
        s.clear(x, y)
    s.outline(dk(CREAM_D, 0.2))
    s.im = s.im.resize((48, 48), Image.NEAREST)
    s.im.save(os.path.join(OUT, name + ".png"))
    SHEET.append((name, s.im))


def star_icon(name="star_icon"):
    s = S(15, 15)
    pts = []
    for k in range(10):
        rad = 7 if k % 2 == 0 else 3
        a = -math.pi / 2 + k * math.pi / 5
        pts.append((7 + math.cos(a) * rad, 7.5 + math.sin(a) * rad))
    s.poly(pts, YELLOW)
    s.p(6, 5, "#ffffff")
    s.save(name)


def menu_bg(name="menu_bg"):
    """Main menu background: a room at night, window, moon, stars and a desk silhouette."""
    W, H = 534, 300
    s = S(W, H)
    for y in range(H):
        t = y / H
        c = mix(NAVY_D, INDIGO, t)
        s.r(0, y, W, 1, c)
    rnd = random.Random(42)
    for _ in range(90):
        s.p(rnd.randint(0, W), rnd.randint(0, 170), mix(CREAM, LAV_L, rnd.random()))
    s.e(400, 26, 46, 46, YELLOW)
    s.e(392, 22, 44, 44, NAVY_D)
    for x in range(0, W, 2):
        hh = 190 + int(14 * math.sin(x * 0.02) + 8 * math.sin(x * 0.07))
        s.r(x, hh, 2, H - hh, mix(LAV, NAVY, 0.55))
    for x in range(0, W, 3):
        hh = 222 + int(10 * math.sin(x * 0.03 + 1))
        s.r(x, hh, 3, H - hh, mix(LAV, NAVY, 0.25))
    s.r(0, 250, W, 50, WOOD_D)
    s.r(0, 250, W, 3, lt(WOOD, 0.1))
    s.save(name, ol=False)


# ============================================================================

# ============================================================================
# v3 ADDITIONS: container fronts, cleaning, stations, new levels, mementos
# ============================================================================

def front_from(src_name, name, cut_y, inner=None):
    """Builds a container's front layer: everything above the cut line and inside the opening is transparent.
    The game draws this layer OVER placed items, so they look like they are inside the container."""
    im = Image.open(os.path.join(OUT, src_name + ".png")).convert("RGBA")
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            hide = y < cut_y
            if inner and not hide:
                ex, ey, ew, eh = inner
                cx, cy = ex + ew / 2.0, ey + eh / 2.0
                if ((x + 0.5 - cx) / (ew / 2.0)) ** 2 + ((y + 0.5 - cy) / (eh / 2.0)) ** 2 <= 1.0:
                    hide = True
            if hide:
                px[x, y] = (0, 0, 0, 0)
    im.save(os.path.join(OUT, name + ".png"))
    SHEET.append((name, im))


def coaster_big(name="coaster"):
    s = S(48, 28)
    s.e(1, 7, 46, 20, dk("#c49a6c", 0.35))
    s.e(1, 3, 46, 20, "#d2a87a")
    s.ering(6, 6, 36, 14, "#b88e60")
    rnd = random.Random(3)
    for _ in range(30):
        a = rnd.random() * math.tau
        rr = rnd.random()
        s.p(24 + math.cos(a) * rr * 18, 13 + math.sin(a) * rr * 8, "#a87e52")
    s.save(name)


def candle_plate_big(name="candle_plate"):
    s = S(50, 26)
    s.e(1, 7, 48, 18, dk(BRASS, 0.35))
    s.e(1, 3, 48, 18, BRASS)
    s.e(6, 6, 38, 11, lt(BRASS, 0.25))
    s.r(44, 9, 5, 4, BRASS)
    s.save(name)


def napkin(name="napkin", used=False):
    s = S(26, 22)
    if used:
        rnd = random.Random(9)
        pts = []
        for i in range(10):
            a = i * math.tau / 10
            rr = rnd.uniform(0.7, 1.0)
            pts.append((13 + math.cos(a) * 11 * rr, 10 + math.sin(a) * 8 * rr))
        s.poly([(x, y + 2) for x, y in pts], dk(CREAM, 0.3))
        s.poly(pts, "#f6efe2")
        s.e(8, 6, 9, 6, "#a8784a")
        s.e(10, 7, 4, 3, "#7a5232")
        s.l(5, 12, 20, 9, dk(CREAM, 0.2))
    else:
        s.r(2, 17, 22, 3, dk(CREAM, 0.25))
        s.bevel(1, 1, 24, 17, "#fffdf8", 0.08)
        s.l(1, 1, 24, 17, "#ece3d4")
        for x in range(2, 24, 3):
            s.p(x, 2, ROSE)
            s.p(x, 16, ROSE)
    s.save(name)


def stain(name, color, w=34, h=18, ring=False, seed=1):
    s = S(w, h)
    rnd = random.Random(seed)
    if ring:
        s.ering(2, 2, w - 4, h - 4, C(color, 150), 2)
        s.ering(4, 4, w - 8, h - 8, C(color, 60), 1)
    else:
        for _ in range(7):
            ww, hh = rnd.randint(w // 3, w - 4), rnd.randint(h // 3, h - 4)
            x, y = rnd.randint(1, w - ww - 1), rnd.randint(1, h - hh - 1)
            s.e(x, y, ww, hh, C(color, 150))
        s.e(w // 3, h // 3, w // 4, h // 4, C(lt(color, 0.3), 120))
    s.save(name, ol=False)


# --- level 4: darkroom -------------------------------------------------------

def film_canister(name, label=YELLOW, cap="#2a2a33", exposed=False):
    s = S(16, 22)
    s.cyl(2, 3, 12, 13, "#3a3f4a", side="#2f333d", rim=cap)
    s.r(2, 9, 12, 7, label)
    s.r(3, 10, 6, 2, CORAL if not exposed else CORAL_D)
    if exposed:
        s.r(9, 13, 4, 2, OL)
    s.r(13, 6, 3, 4, "#d9c8a0")
    s.save(name)


def negative_strip(name="negative_strip"):
    s = S(40, 13)
    s.slab(1, 1, 38, 9, 2, "#5a3a2a", front="#3a2418")
    for x in range(2, 38, 3):
        s.p(x, 2, "#d9c08a")
        s.p(x, 9, "#d9c08a")
    for i in range(4):
        s.r(3 + i * 9, 4, 7, 4, "#8a6a4a")
        s.p(5 + i * 9, 5, "#c9a87a")
    s.save(name)


def bw_photo(name, seed=1):
    s = S(24, 20)
    rnd = random.Random(seed)
    s.r(1, 17, 22, 2, "#cfcfcf")
    s.bevel(1, 1, 22, 17, "#fbfbfb", 0.05)
    s.r(3, 3, 18, 12, "#8a8a8a")
    s.r(3, 3, 18, 5, "#b9b9b9")
    for _ in range(2):
        x = rnd.randint(5, 15)
        s.e(x, 6, 5, 5, "#4a4a4a")
        s.r(x, 10, 5, 5, "#4a4a4a")
    s.save(name)


def contact_print(name="contact_sheet"):
    s = S(30, 36)
    s.r(1, 33, 28, 2, "#cfcfcf")
    s.bevel(1, 1, 28, 33, "#fbfbfb", 0.05)
    for j in range(4):
        for i in range(3):
            s.r(3 + i * 9, 3 + j * 7, 7, 5, "#7a7a7a" if (i + j) % 2 else "#a0a0a0")
    s.e(12, 17, 5, 5, CORAL_D)
    s.save(name)


def loupe(name="loupe"):
    s = S(26, 26)
    s.r(15, 15, 4, 10, WOOD_D)
    s.l(14, 14, 20, 22, WOOD_D, 3)
    s.e(1, 1, 18, 18, STEEL)
    s.e(3, 3, 14, 14, (200, 235, 245, 170))
    s.p(6, 6, "#ffffff")
    s.p(7, 6, "#ffffff")
    s.save(name)


def dev_tray(name="dev_tray", liquid="#c9b36a"):
    s = S(76, 46)
    s.slab(1, 1, 74, 34, 8, "#e8ecf2", front="#b9c0cc")
    s.r(5, 5, 66, 26, liquid)
    s.r(5, 5, 66, 3, dk(liquid, 0.25))
    s.r(10, 12, 20, 1, lt(liquid, 0.4))
    s.r(40, 20, 16, 1, lt(liquid, 0.4))
    s.save(name)


def lightbox(name="lightbox"):
    s = S(70, 50)
    s.slab(1, 1, 68, 38, 8, "#3a3f4a")
    s.r(5, 5, 60, 30, "#fffbe8")
    s.r(5, 5, 60, 3, "#ffffff")
    s.r(8, 32, 54, 1, "#f2ecd0")
    s.save(name)


def drying_line(name="drying_line"):
    s = S(120, 34)
    s.r(2, 2, 4, 30, WOOD_D)
    s.r(114, 2, 4, 30, WOOD_D)
    s.l(6, 6, 114, 8, "#d8d0c0")
    for x in (24, 48, 72, 96):
        s.r(x, 4, 3, 7, MUSTARD)
    s.save(name)


def safelight(name="safelight"):
    s = S(36, 40)
    s.e(4, 30, 28, 9, (0, 0, 0, 70))
    s.cyl(10, 24, 16, 8, "#3a3f4a", side="#2f333d")
    s.r(16, 12, 4, 14, "#2f333d")
    s.e(2, 1, 32, 16, "#b8323a")
    s.e(5, 2, 26, 10, "#e85a5a")
    s.e(9, 3, 12, 5, "#ff9a8a")
    s.save(name)


def enlarger(name="enlarger"):
    s = S(70, 84)
    s.slab(4, 60, 62, 14, 8, "#2f333d")
    s.r(52, 4, 6, 60, "#4a5060")
    s.r(53, 4, 2, 60, "#6a7080")
    s.bevel(14, 10, 40, 22, "#3a3f4a")
    s.r(16, 12, 36, 4, "#5a6070")
    s.cyl(26, 30, 16, 16, "#22252e", side="#2a2d36", rim="#4a5060")
    s.e(28, 44, 12, 5, "#7fb8d0")
    s.save(name)


def tongs(name="tongs"):
    s = S(34, 12)
    s.l(2, 3, 30, 5, "#e85a5a", 2)
    s.l(2, 8, 30, 6, "#e85a5a", 2)
    s.r(28, 4, 4, 3, STEEL)
    s.save(name)


def chem_bottle(name, color="#7a4a2a", label=CREAM):
    s = S(18, 32)
    s.cyl(5, 1, 8, 5, "#2a2a33", side="#2a2a33")
    s.cyl(2, 6, 14, 20, color, side=color, rim=lt(color, 0.2))
    s.r(2, 13, 14, 8, label)
    s.r(4, 15, 9, 1, "#7a7366")
    s.r(4, 17, 6, 1, "#7a7366")
    s.r(3, 10, 2, 14, lt(color, 0.45))
    s.save(name)


def kitchen_timer(name="timer"):
    s = S(22, 24)
    s.e(2, 18, 18, 5, (0, 0, 0, 70))
    s.e(1, 4, 20, 18, ROSE)
    s.e(1, 2, 20, 18, lt(ROSE, 0.15))
    s.e(5, 5, 12, 10, CREAM)
    s.l(11, 10, 11, 6, OL)
    s.r(9, 0, 4, 3, OL)
    s.save(name)


def clothespin(name="clothespin"):
    s = S(8, 16)
    s.slab(1, 1, 6, 12, 2, WOOD)
    s.r(3, 1, 1, 12, dk(WOOD, 0.3))
    s.r(1, 6, 6, 2, STEEL)
    s.save(name)


# --- level 5: office -----------------------------------------------------------

def paper_sheet(name, punched=False, stamped=False, color="#fbfaf6"):
    s = S(26, 33)
    s.r(1, 30, 24, 2, "#d8d2c4")
    s.bevel(1, 1, 24, 30, color, 0.05)
    s.r(5, 4, 14, 2, NAVY_M)
    s.text_lines(5, 9, 16, 7, "#b9b3a6", gap=3, seed=sum(map(ord, name)))
    if punched:
        for y in (8, 23):
            s.e(2, y, 3, 3, "#6a5a4a")
    if stamped:
        s.ering(13, 19, 10, 10, CORAL_D, 1)
        s.e(16, 22, 4, 4, CORAL_D)
    s.save(name)


def loose_pages(name="loose_pages"):
    s = S(30, 36)
    s.r(5, 33, 24, 2, "#d8d2c4")
    s.bevel(5, 4, 24, 29, "#efece4", 0.05)
    s.bevel(1, 1, 24, 30, "#fbfaf6", 0.05)
    s.text_lines(4, 6, 16, 7, "#b9b3a6", gap=3, seed=31)
    s.save(name)


def stapled_report(name="stapled_report"):
    s = S(28, 35)
    s.r(3, 32, 24, 2, "#d8d2c4")
    s.bevel(3, 3, 24, 29, "#efece4", 0.05)
    s.bevel(1, 1, 24, 30, "#fbfaf6", 0.05)
    s.r(3, 3, 5, 1, STEEL)
    s.r(4, 4, 1, 2, STEEL)
    s.r(5, 8, 14, 2, NAVY_M)
    s.text_lines(5, 13, 16, 6, "#b9b3a6", gap=3, seed=32)
    s.save(name)


def hole_punch(name="hole_punch"):
    s = S(46, 34)
    s.e(3, 26, 40, 7, (0, 0, 0, 70))
    s.slab(2, 14, 42, 10, 6, "#3a3f4a")
    s.poly([(4, 14), (42, 14), (38, 4), (8, 4)], CORAL)
    s.poly([(8, 4), (38, 4), (37, 6), (9, 6)], lt(CORAL, 0.35))
    s.r(10, 22, 4, 2, OL)
    s.r(32, 22, 4, 2, OL)
    s.save(name)


def stapler_big(name="staple_station"):
    s = S(46, 26)
    s.e(3, 19, 40, 6, (0, 0, 0, 70))
    s.slab(2, 12, 42, 6, 4, "#2f333d")
    s.poly([(4, 12), (44, 10), (44, 5), (6, 3), (3, 6)], TEAL)
    s.poly([(6, 3), (44, 5), (44, 6), (6, 5)], lt(TEAL, 0.4))
    s.r(38, 8, 6, 2, STEEL)
    s.save(name)


def binder(name="binder"):
    s = S(66, 76)
    s.r(1, 66, 64, 8, dk(NAVY_M, 0.35))
    s.bevel(1, 1, 64, 66, NAVY_M)
    s.r(5, 5, 56, 58, "#fbfaf6")
    for y in (14, 50):
        s.ering(6, y, 8, 8, STEEL, 2)
    s.r(4, 5, 3, 58, dk(NAVY_M, 0.2))
    s.save(name)


def ink_pad(name="stamp_station"):
    s = S(44, 30)
    s.e(3, 23, 38, 6, (0, 0, 0, 70))
    s.slab(2, 8, 24, 12, 4, "#3a3f4a")
    s.r(5, 10, 18, 8, CORAL_D)
    s.cyl(28, 2, 12, 12, WOOD_D, side=WOOD_D, rim=lt(WOOD, 0.1))
    s.r(27, 18, 14, 4, OL)
    s.save(name)


def old_pc(name="old_pc"):
    s = S(96, 84)
    s.slab(8, 56, 80, 10, 8, "#d9d2c0", front="#b9b09c")
    for row in range(2):
        for k in range(12):
            s.r(12 + k * 6 + row * 2, 58 + row * 4, 5, 3, "#a89f8a")
    s.bevel(14, 2, 68, 50, "#e6dfcc")
    s.r(20, 7, 56, 38, "#24303a")
    s.r(22, 9, 52, 34, "#1f6b5a")
    s.r(25, 12, 30, 2, "#9fe8c8")
    s.r(25, 16, 20, 2, "#9fe8c8")
    s.r(25, 20, 3, 4, "#9fe8c8")
    s.r(40, 46, 16, 8, "#cfc7b2")
    s.e(70, 47, 4, 4, "#4fae6c")
    s.save(name)


def walkman(name="walkman"):
    s = S(26, 32)
    s.slab(1, 1, 24, 26, 3, "#3b4a7a")
    s.r(4, 4, 18, 12, "#1d2540")
    s.e(6, 7, 5, 5, STEEL)
    s.e(15, 7, 5, 5, STEEL)
    s.r(4, 19, 18, 4, CORAL)
    s.r(5, 20, 4, 2, CREAM)
    s.save(name)


def calculator(name="calculator"):
    s = S(24, 32)
    s.slab(1, 1, 22, 26, 3, "#5a616b")
    s.r(4, 4, 16, 6, "#b9d8a0")
    for j in range(4):
        for i in range(4):
            s.r(4 + i * 4, 13 + j * 3, 3, 2, CORAL if i == 3 else CREAM)
    s.save(name)


def globe(name="globe"):
    s = S(36, 46)
    s.e(6, 38, 24, 7, (0, 0, 0, 70))
    s.cyl(10, 34, 16, 5, BRASS, side=MUSTARD_D)
    s.r(17, 26, 2, 9, MUSTARD_D)
    s.d.arc([2, 2, 34, 34], 200, 30, fill=C(BRASS), width=2)
    s.e(5, 4, 26, 26, "#5aa0d8")
    s.e(9, 8, 8, 6, "#6fbf87")
    s.e(18, 14, 9, 8, "#6fbf87")
    s.e(12, 20, 5, 4, "#6fbf87")
    s.p(9, 7, "#ffffff")
    s.save(name)


def ledger(name="ledger"):
    book(name, 27, 33, "#3f5a4a", label=CREAM, emblem=BRASS)


def business_cards(name="business_cards"):
    s = S(22, 14)
    for i in range(3):
        s.r(1 + i, 9 - i, 19, 2, "#d9d2c4")
    s.bevel(1, 1, 19, 10, "#fbfaf6", 0.05)
    s.r(3, 3, 8, 2, NAVY_M)
    s.r(3, 7, 12, 1, "#b9b3a6")
    s.save(name)


def paperweight(name="paperweight"):
    s = S(20, 16)
    s.e(1, 4, 18, 11, (0, 0, 0, 60))
    s.e(1, 1, 18, 12, (180, 220, 240, 200))
    s.e(5, 4, 8, 5, ROSE)
    s.e(8, 5, 4, 3, YELLOW)
    s.p(4, 3, "#ffffff")
    s.save(name)


def floppy(name="floppy", color=NAVY_M):
    s = S(20, 21)
    s.slab(1, 1, 18, 17, 2, color)
    s.r(5, 1, 10, 6, STEEL)
    s.r(11, 2, 2, 4, color)
    s.r(4, 10, 12, 7, CREAM)
    s.save(name)


# --- level 6: childhood desk -------------------------------------------------

DRAWING = None


def _drawing_full():
    s = S(48, 36)
    s.r(0, 0, 48, 36, "#fffaf0")
    s.r(0, 24, 48, 12, "#bfe6a8")
    s.e(36, 3, 9, 9, YELLOW)
    for i in range(6):
        s.l(40, 7, 40 + int(8 * math.cos(i)), 7 + int(8 * math.sin(i)), YELLOW)
    s.r(8, 12, 14, 12, CORAL)
    s.poly([(6, 12), (15, 4), (24, 12)], CORAL_D)
    s.r(13, 17, 4, 7, WOOD_D)
    s.e(27, 14, 6, 6, "#f2c6a0")
    s.r(28, 20, 4, 8, LAV)
    s.e(34, 18, 4, 4, "#f2c6a0")
    s.r(34, 22, 4, 6, TEAL)
    s.l(32, 21, 34, 23, "#2b1d2e")
    return s.im


def drawing_pieces():
    full = _drawing_full()
    cuts = [(0, 0, 24, 18), (24, 0, 24, 18), (0, 18, 24, 18), (24, 18, 24, 18)]
    for i, (x, y, w, h) in enumerate(cuts):
        s = S(w + 2, h + 4)
        piece = full.crop((x, y, x + w, y + h))
        s.r(1, h + 1, w, 2, CREAM_D)
        s.im.alpha_composite(piece, (1, 1))
        rnd = random.Random(i)
        for k in range(1, w, 3):
            if rnd.random() < 0.5:
                s.clear(k, 1 if y == 0 else h)
        s.save("drawing_piece_%d" % (i + 1))
    for n in range(5):
        s = S(58, 50)
        s.slab(1, 1, 56, 44, 4, WOOD)
        s.r(5, 5, 48, 36, "#e9dcc6")
        for i in range(n):
            x, y, w, h = cuts[i]
            s.im.alpha_composite(full.crop((x, y, x + w, y + h)), (5 + x, 5 + y))
        if n < 4:
            for i in range(n, 4):
                x, y, w, h = cuts[i]
                s.r(5 + x + 2, 5 + y + 2, w - 4, h - 4, "#ddcfb6")
        s.save("frame_%d" % n)


def piggy_bank(name="piggy_bank"):
    s = S(34, 28)
    s.e(4, 22, 26, 5, (0, 0, 0, 70))
    s.e(2, 6, 28, 18, "#f5a9c0")
    s.e(24, 10, 9, 8, "#f5a9c0")
    s.e(27, 12, 4, 4, "#e88aa6")
    s.poly([(8, 7), (10, 1), (14, 6)], "#f5a9c0")
    for x in (7, 22):
        s.r(x, 20, 4, 5, "#e88aa6")
    s.r(12, 6, 8, 2, OL)
    s.p(24, 11, OL)
    s.e(6, 9, 8, 4, lt("#f5a9c0", 0.45))
    s.save(name)


def toy_car(name="toy_car", color=CORAL):
    s = S(30, 20)
    s.e(3, 15, 24, 4, (0, 0, 0, 70))
    s.slab(1, 7, 28, 6, 3, color)
    s.bevel(7, 2, 15, 6, lt(color, 0.15))
    s.r(9, 3, 5, 3, "#bfe6f0")
    s.r(15, 3, 5, 3, "#bfe6f0")
    for x in (5, 20):
        s.e(x, 12, 6, 6, OL)
        s.e(x + 2, 14, 2, 2, STEEL)
    s.save(name)


def windup_mouse(name="windup_mouse"):
    s = S(28, 20)
    s.e(3, 15, 22, 4, (0, 0, 0, 70))
    s.e(4, 4, 20, 13, "#b9bec7")
    s.e(18, 2, 7, 7, "#d6dae0")
    s.e(20, 4, 3, 3, ROSE)
    s.p(22, 9, OL)
    s.l(4, 12, 0, 8, ROSE)
    s.r(10, 1, 2, 4, BRASS)
    s.r(7, 0, 8, 2, BRASS)
    s.save(name)


def crayon(name, color):
    s = S(30, 8)
    s.r(2, 5, 24, 2, dk(color, 0.45))
    s.bevel(1, 1, 22, 5, color)
    s.r(5, 1, 12, 5, lt(color, 0.35))
    s.r(6, 2, 10, 3, color)
    s.poly([(23, 1), (29, 3), (23, 5)], color)
    s.save(name)


def crayon_box(name="crayon_box"):
    s = S(54, 34)
    s.slab(1, 6, 52, 18, 8, YELLOW, front=MUSTARD)
    s.r(4, 9, 46, 12, dk(YELLOW, 0.35))
    for x in range(6, 48, 11):
        s.r(x, 9, 2, 12, MUSTARD_D)
    s.r(16, 26, 22, 4, CORAL)
    s.save(name)


def sticker_sheet(name="stickers"):
    s = S(26, 32)
    s.r(1, 29, 24, 2, CREAM_D)
    s.bevel(1, 1, 24, 28, "#fdfbf6", 0.05)
    for (x, y, c) in ((5, 5, CORAL), (14, 6, TEAL), (6, 15, YELLOW), (15, 16, LAV_L), (9, 22, ROSE)):
        s.e(x, y, 7, 7, c)
        s.p(x + 2, y + 2, "#ffffff")
    s.save(name)


def juice_box(name="juice_box"):
    s = S(20, 30)
    s.slab(2, 4, 16, 20, 4, "#ff9a3c", front="#d97a24")
    s.r(4, 8, 12, 9, CREAM)
    s.e(7, 9, 6, 6, "#ffb347")
    s.l(13, 4, 16, 0, ROSE, 2)
    s.save(name)


def teddy(name="teddy"):
    s = S(26, 30)
    s.e(3, 25, 20, 4, (0, 0, 0, 70))
    s.e(4, 12, 18, 15, "#c98a5a")
    s.e(6, 2, 14, 13, "#c98a5a")
    s.e(4, 1, 6, 6, "#c98a5a")
    s.e(16, 1, 6, 6, "#c98a5a")
    s.e(9, 7, 8, 6, "#e8b88a")
    s.p(10, 6, OL)
    s.p(15, 6, OL)
    s.p(13, 9, OL)
    s.r(8, 14, 10, 2, CORAL)
    s.save(name)


def snow_globe(name="snow_globe"):
    s = S(24, 30)
    s.e(3, 25, 18, 4, (0, 0, 0, 70))
    s.slab(4, 20, 16, 3, 4, WOOD_D)
    s.e(2, 1, 20, 21, (190, 225, 245, 190))
    s.r(9, 12, 6, 6, CORAL)
    s.poly([(8, 12), (12, 8), (16, 12)], CORAL_D)
    for (x, y) in ((6, 6), (16, 5), (11, 4), (7, 14), (17, 13)):
        s.p(x, y, "#ffffff")
    s.p(5, 4, "#ffffff")
    s.save(name)


def kids_book(name="kids_book"):
    book(name, 26, 26, TEAL, label=YELLOW, emblem=CORAL, depth=3)


def puzzle_piece(name="puzzle_piece"):
    s = S(18, 18)
    s.r(3, 4, 11, 10, "#bfe6a8")
    s.e(6, 1, 5, 5, "#bfe6a8")
    s.e(12, 6, 5, 5, "#bfe6a8")
    s.r(4, 6, 6, 3, CORAL)
    s.save(name)


# --- combined mementos (My Desk) ---------------------------------------------

def photo_whole(name="photo_whole"):
    s = S(46, 32)
    s.r(1, 29, 44, 2, CREAM_D)
    s.bevel(1, 1, 44, 28, "#fbf6ec", 0.06)
    s.r(3, 3, 40, 20, "#c49a6c")
    s.r(3, 3, 40, 7, lt("#c49a6c", 0.22))
    for fx, man in ((14, False), (31, True)):
        hc = dk("#c49a6c", 0.45)
        s.e(fx - 3, 8, 7, 7, hc)
        s.r(fx - 5, 15, 11, 8, hc)
        if man:
            s.r(fx - 4, 7, 9, 2, dk("#c49a6c", 0.6))
        else:
            s.r(fx - 4, 9, 2, 8, dk("#c49a6c", 0.55))
            s.r(fx + 3, 9, 2, 8, dk("#c49a6c", 0.55))
    s.l(23, 1, 23, 28, "#d8cdb8")
    s.text_lines(4, 25, 16, 1, "#b8ad99", seed=2)
    s.save(name)


def letter_sealed(name="letter_sealed"):
    s = S(38, 26)
    s.r(1, 23, 36, 2, dk("#f6e6c8", 0.3))
    s.bevel(1, 1, 36, 23, "#f6e6c8", 0.12)
    s.l(1, 1, 18, 12, dk("#f6e6c8", 0.22))
    s.l(36, 1, 19, 12, dk("#f6e6c8", 0.22))
    s.e(15, 9, 7, 6, CORAL_D)
    s.r(27, 3, 8, 9, "#fffaf0")
    s.r(28, 4, 6, 7, CORAL_D)
    s.p(31, 6, lt(CORAL_D, 0.6))
    s.text_lines(4, 17, 10, 3, dk("#f6e6c8", 0.3), seed=8)
    s.save(name)


def bundle(name, items_colors, ribbon=ROSE):
    s = S(38, 30)
    for i, c in enumerate(items_colors):
        off = i * 3
        s.r(1 + off, 24 - off, 32, 2, dk(c, 0.3))
        s.bevel(1 + off, 4 - off + 6, 32, 15, c, 0.1)
    s.r(15, 1, 4, 27, ribbon)
    s.r(1, 14, 36, 3, ribbon)
    s.e(13, 10, 8, 6, lt(ribbon, 0.2))
    s.save(name)


def tape_and_player(name="voice_tape"):
    s = S(42, 32)
    s.slab(1, 4, 24, 24, 3, NAVY_M)
    s.r(4, 7, 18, 10, NAVY_D)
    s.e(6, 9, 5, 5, STEEL)
    s.e(15, 9, 5, 5, STEEL)
    s.slab(18, 12, 22, 14, 2, "#3a3f4a")
    s.bevel(20, 14, 18, 7, CREAM, 0.1)
    s.r(21, 15, 16, 2, CORAL)
    s.l(25, 2, 30, 10, CORAL, 2)
    s.save(name)


def family_album(name="family_album"):
    s = S(36, 34)
    s.r(2, 29, 33, 4, PAPER)
    s.bevel(1, 1, 34, 29, "#7a3f5a")
    s.r(1, 1, 4, 29, dk("#7a3f5a", 0.3))
    s.bevel(10, 6, 20, 16, "#fbf6ec", 0.06)
    s.r(12, 8, 16, 10, "#c49a6c")
    s.e(15, 10, 4, 4, dk("#c49a6c", 0.4))
    s.e(21, 10, 4, 4, dk("#c49a6c", 0.4))
    s.r(12, 25, 18, 2, BRASS)
    s.save(name)


def last_frame(name="last_frame"):
    s = S(28, 32)
    s.r(1, 29, 26, 2, "#cfcfcf")
    s.bevel(1, 1, 26, 28, "#fbfbfb", 0.05)
    s.r(3, 3, 22, 20, "#8a8a8a")
    s.r(3, 3, 22, 8, "#b9b9b9")
    s.e(11, 9, 6, 6, "#4a4a4a")
    s.r(10, 15, 8, 8, "#4a4a4a")
    s.e(15, 4, 4, 4, "#e0e0e0")
    s.text_lines(4, 25, 14, 1, "#b9b9b9", seed=3)
    s.save(name)


def loaded_camera(name="camera_loaded"):
    s = S(36, 25)
    s.r(2, 20, 32, 4, "#22252e")
    s.bevel(2, 6, 32, 15, "#3a3f4a")
    s.r(2, 10, 32, 6, "#8a5a3a")
    s.bevel(5, 3, 7, 4, "#3a3f4a")
    s.bevel(24, 3, 6, 4, STEEL)
    s.e(11, 6, 16, 16, "#22252e")
    s.e(13, 8, 12, 12, "#4a5568")
    s.e(15, 10, 8, 8, "#2a6f8f")
    s.p(17, 12, "#ffffff")
    s.r(28, 8, 4, 3, "#e85a5a")
    s.save(name)


# --- rooms -------------------------------------------------------------------

def extra_rooms():
    room("room_darkroom", "#3a2f4a", desk="#c8946a", floor="#1d1a2a", theme="darkroom")
    room("room_office", "#3f8f86", desk="#b98258", floor="#2a2438", theme="office")
    room("room_kids", "#f2b8c6", desk="#f0d0a0", floor="#8f7cc0", theme="kids")
    room("room_mine", "#8f7cc0", desk="#e8b878", floor=INDIGO, theme="mine")


def build_v3():
    coaster_big()
    candle_plate_big()
    front_from("pen_cup", "pen_cup_front", 10, (4, 3, 28, 14))
    front_from("jar", "jar_front", 10, (4, 3, 28, 14))
    front_from("basket", "basket_front", 16)
    front_from("tray", "tray_front", 58)
    front_from("paint_box", "paint_box_front", 58)
    napkin("napkin")
    napkin("napkin_used", used=True)
    stain("coffee_ring", "#7a4a2a", ring=True)
    stain("coffee_spill", "#7a4a2a", 36, 20, seed=2)
    stain("ink_stain", "#2a2f5a", 30, 18, seed=3)
    stain("paint_spill", "#8f6ab0", 36, 20, seed=4)
    stain("chem_spill", "#b8b04a", 40, 20, seed=5)
    stain("juice_spill", "#ff9a3c", 36, 20, seed=6)
    # level 4
    film_canister("film_roll")
    film_canister("film_exposed", label=CORAL, exposed=True)
    negative_strip()
    bw_photo("photo_dev_a", 1)
    bw_photo("photo_dev_b", 2)
    contact_print()
    loupe()
    dev_tray()
    lightbox()
    drying_line()
    safelight()
    enlarger()
    tongs()
    chem_bottle("chem_dev", "#7a4a2a")
    chem_bottle("chem_fix", "#2f6b8f")
    kitchen_timer()
    clothespin()
    loaded_camera()
    # level 5
    paper_sheet("report_page")
    paper_sheet("report_page_punched", punched=True)
    paper_sheet("invoice", color="#fff6e6")
    paper_sheet("invoice_stamped", stamped=True, color="#fff6e6")
    loose_pages()
    stapled_report()
    hole_punch()
    stapler_big()
    binder()
    ink_pad()
    old_pc()
    walkman()
    calculator()
    globe()
    ledger()
    business_cards()
    paperweight()
    floppy()
    # level 6
    drawing_pieces()
    piggy_bank()
    toy_car()
    windup_mouse()
    crayon("crayon_red", CORAL_D)
    crayon("crayon_blue", NAVY_M)
    crayon("crayon_yellow", MUSTARD)
    crayon("crayon_green", "#4fae6c")
    crayon_box()
    front_from("crayon_box", "crayon_box_front", 18)
    sticker_sheet()
    juice_box()
    teddy()
    snow_globe()
    kids_book()
    puzzle_piece()
    # mementos
    photo_whole()
    letter_sealed()
    bundle("summer_1975", [CORAL, "#f7b9a0", CREAM])
    bundle("two_letters", ["#f6e6c8", "#efe0bf"], ribbon=CORAL_D)
    tape_and_player()
    family_album()
    last_frame()
    extra_rooms()



# ============================================================================
# v4: themed drawer sets per desk and dust marks
# ============================================================================

def drawer_styled(base, color, knob, deco="", open_=False, locked=False):
    w, h = 94, 24
    s = S(w, h + (8 if open_ else 0))
    y = 0
    if open_:
        s.r(4, 0, w - 8, 9, dk(color, 0.65))
        s.r(4, 0, w - 8, 2, dk(color, 0.5))
        y = 8
    s.bevel(1, y + 1, w - 2, h - 2, color, 0.2)
    s.r(4, y + 3, w - 8, 1, lt(color, 0.15))
    s.r(4, y + h - 5, w - 8, 1, dk(color, 0.15))
    if deco == "splatter":
        rnd = random.Random(sum(map(ord, base)))
        for _ in range(9):
            s.e(rnd.randint(6, w - 10), y + rnd.randint(4, h - 6), rnd.randint(2, 4), 2,
                rnd.choice([CORAL, TEAL, MUSTARD, LAV_L, ROSE]))
    if deco == "slim":
        s.r(w // 2 - 16, y + 10, 32, 3, knob)
        s.r(w // 2 - 16, y + 10, 32, 1, lt(knob, 0.45))
        s.r(w // 2 - 16, y + 12, 32, 1, dk(knob, 0.3))
    elif deco == "round":
        s.e(w // 2 - 5, y + 7, 10, 10, dk(knob, 0.25))
        s.e(w // 2 - 5, y + 6, 10, 9, knob)
        s.p(w // 2 - 2, y + 8, "#ffffff")
    elif deco == "label":
        s.bevel(w // 2 - 11, y + 4, 22, 8, BRASS)
        s.r(w // 2 - 9, y + 6, 18, 4, CREAM)
        s.r(w // 2 - 7, y + 7, 12, 1, dk(CREAM, 0.4))
        s.bevel(w // 2 - 6, y + 14, 12, 4, knob)
    else:
        s.bevel(w // 2 - 10, y + 9, 20, 5, knob)
        s.r(w // 2 - 9, y + 10, 18, 1, lt(knob, 0.45))
    if locked:
        lx = w // 2 + (16 if deco in ("label", "round") else 0) - 3
        s.bevel(lx, y + 15, 6, 6, STEEL)
        s.p(lx + 3, y + 17, OL)
        s.p(lx + 3, y + 18, OL)
    name = base + ("_open" if open_ else "") + ("_locked" if locked else "")
    s.save(name)


def drawer_set(base, color, knob, deco="", inside=None):
    drawer_styled(base, color, knob, deco)
    drawer_styled(base, color, knob, deco, open_=True)
    drawer_styled(base, color, knob, deco, locked=True)
    if inside:
        drawer_interior("drawer_inside_" + inside, color)


def dust(name="dust"):
    s = S(36, 20)
    rnd = random.Random(12)
    for _ in range(60):
        x, y = rnd.randint(2, 33), rnd.randint(2, 17)
        if ((x - 18) / 17.0) ** 2 + ((y - 10) / 9.0) ** 2 <= 1.0:
            s.p(x, y, C("#e8e0d0", rnd.randint(90, 170)))
    for _ in range(5):
        x, y = rnd.randint(8, 26), rnd.randint(5, 14)
        s.r(x, y, rnd.randint(2, 5), 1, C("#d8cfbf", 160))
    s.save(name, ol=False)


def build_v4():
    drawer_set("drawer_classic", WOOD_D, BRASS, inside="classic")
    drawer_set("drawer_atelier", "#d6a66a", TEAL, "splatter", inside="atelier")
    drawer_set("drawer_modern", "#e3c39a", STEEL, "slim", inside="modern")
    drawer_set("drawer_darkroom", "#3d3450", "#e85a5a", "round", inside="darkroom")
    drawer_set("drawer_office", "#6b4528", BRASS, "label", inside="office")
    drawer_set("drawer_kids_a", "#f5a9c0", YELLOW, "round", inside="kids")
    drawer_set("drawer_kids_b", "#8fd8c8", CORAL, "round")
    drawer_set("drawer_kids_c", "#ffd98a", TEAL, "round")
    dust()


def main():
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.endswith(".png"):
            os.remove(os.path.join(OUT, f))
    # shared / level 1
    pen("pen")
    pen("pen_black", "#2f2f3a", STEEL)
    pencil("pencil")
    pencil("pencil_broken", broken=True)
    book("dictionary", 25, 33, "#8a3a4a", emblem=MUSTARD)
    book("poems", 23, 30, "#2f7a64", emblem=CREAM)
    book("diary", 25, 31, "#6b4a8a", emblem=MUSTARD)
    book("novel_ref", 23, 31, NAVY_M, emblem=CORAL)
    book("cookbook", 24, 30, CORAL_D, emblem=YELLOW)
    notebook("notebook")
    cup("cup", CREAM, False)
    cup("cup_dirty", CREAM, True)
    cup("mug", MUSTARD, False)
    cup("mug_dirty", MUSTARD, True)
    cup("mug_paint", LAV_L, False)
    cup("mug_paint_dirty", LAV_L, True, liquid="#4a6fa8")
    crumpled("crumpled_a", 1)
    crumpled("crumpled_b", 2, 19, 18)
    crumpled("crumpled_c", 3, 19, 19)
    crumpled("crumpled_d", 6)
    crumpled("sketch_a", 4, 20, 19, "#f4ecda")
    crumpled("sketch_b", 5, 19, 19, "#f4ecda")
    letter("letter")
    letter("letter_old", "#efe0bf", MUSTARD_D, empty_stamp=False)
    stamp("stamp_tulip", CORAL_D, "tulip")
    stamp("stamp_blue", NAVY_M, "dot")
    stamp("stamp_bird", "#4fae6c", "bird")
    stamp("stamp_sea", TEAL_D, "wave")
    stamp("stamp_anchor", NAVY, "anchor")
    stamp("stamp_heart", ROSE, "heart")
    stamp("stamp_tower", LAV, "tower")
    bill()
    wood_box("box_locked", True)
    wood_box("box_open", False)
    key("key")
    key("silver_key", STEEL)
    photo("photo_left", torn="right", figure="woman")
    photo("photo_right", tone="#b98f62", torn="left", figure="man")
    ticket("ticket")
    magazine("magazine_a", TEAL, CORAL, seed=1)
    magazine("magazine_b", CORAL, YELLOW, seed=2)
    magazine("magazine_c", LAV, TEAL, seed=4)
    magazine_stack()
    figurine_cat()
    figurine_owl()
    figurine_elephant()
    clock()
    glasses()
    candle()
    candle_burnt()
    matchbox()
    stapler()
    tape()
    scissors()
    ruler()
    eraser()
    sharpener()
    button_jar()
    camera()
    postcard("postcard")
    postcard("postcard_b", "#f7b9a0", TEAL_D, CREAM)
    ink_bottle()
    succulent()
    # small drawer items
    paperclip()
    paperclip("paperclip_gold", BRASS)
    sewing_button("button_red", CORAL)
    sewing_button("button_blue", NAVY_M)
    sewing_button("button_teal", TEAL)
    coin()
    coin("coin_silver", STEEL)
    thimble()
    safety_pin()
    rubber_band()
    marble()
    marble("marble_rose", ROSE)
    earring()
    battery()
    receipt()
    # level 2
    brush("brush_red", CORAL)
    brush("brush_blue", NAVY_M)
    brush("brush_green", "#4fae6c")
    brush("brush_dirty", "#4fae6c", dirty=LAV)
    tube("tube_red", CORAL_D)
    tube("tube_blue", NAVY_M)
    tube("tube_yellow", MUSTARD)
    tube("tube_dried", "#4fae6c", dried=True)
    palette("palette")
    palette("palette_dirty", True)
    sketchbook()
    rag()
    music_box("music_box_locked", True)
    music_box("music_box_open", False)
    bottle("turpentine")
    water_jar("water_jar", False)
    water_jar("water_jar_dirty", True)
    charcoal()
    palette_knife()
    clay_figure()
    canvas_small()
    tape_roll()
    sponge()
    paper_roll()
    art_mag()
    final_letter()
    # level 3
    highlighter("highlighter")
    highlighter("highlighter_pink", ROSE)
    manuscript()
    can()
    sticky("sticky_yellow", "#ffe27a")
    sticky("sticky_pink", "#ffb3c7")
    sticky("sticky_green", "#b8eab0")
    sticky("sticky_blue", "#b3dcf5")
    headphones()
    envelope("envelope")
    cassette()
    phone()
    water_bottle()
    snack()
    polaroid("polaroid_a", TEAL)
    polaroid("polaroid_b", CORAL)
    earbuds()
    tea_bag()
    keychain()
    lip_balm()
    desk_calendar()
    mini_notebook()
    # decor & zones
    typewriter()
    lamp()
    modern_lamp()
    pen_cup()
    jar_zone()
    shelf()
    rack()
    tray()
    paint_box()
    folder()
    board()
    coaster()
    figurine_riser()
    magazine_basket()
    candle_tray()
    canvas_decor()
    laptop()
    plant_big()
    drawer_front("drawer")
    drawer_front("drawer_open", open_=True)
    drawer_front("drawer_locked", locked=True)
    drawer_interior("drawer_inside")
    organizer("organizer_4", [(6, 6, 48, 34), (58, 6, 48, 34), (110, 6, 48, 34), (6, 44, 152, 36)])
    organizer("organizer_3", [(6, 6, 72, 74), (82, 6, 76, 34), (82, 44, 76, 36)])
    false_bottom()
    room("room_classic", LAV, desk=WOOD, floor=INDIGO, theme="classic")
    room("room_atelier", "#7d6bb0", desk="#e8b878", floor="#33305a", theme="atelier")
    room("room_modern", NAVY_M, desk="#eac08e", floor=NAVY_D, theme="modern")
    menu_bg()
    # tools & badges
    tool_trash()
    tool_clean()
    tool_archive()
    archive_lid()
    for k in BADGE_COLORS:
        medal(k)
    star_icon()
    # UI
    ui_box("ui_panel", CREAM)
    ui_box("ui_panel_dark", NAVY, edge="#121a30", hl=NAVY_M, shade=NAVY_D)
    ui_box("ui_slot", NAVY_M, edge="#121a30", hl=lt(NAVY_M, 0.15), shade=NAVY)
    ui_box("ui_slot_trash", CORAL, edge=OL)
    ui_box("ui_slot_clean", TEAL, edge=OL)
    ui_box("ui_slot_archive", MUSTARD, edge=OL)
    ui_box("ui_slot_hot", YELLOW, edge=OL)
    ui_box("ui_button", CORAL, w=20, h=16)
    ui_box("ui_button_hover", lt(CORAL, 0.15), w=20, h=16)
    ui_box("ui_button_pressed", CORAL_D, w=20, h=16, bottom=1)
    ui_box("ui_button_teal", TEAL, w=20, h=16)
    ui_box("ui_button_teal_hover", lt(TEAL, 0.15), w=20, h=16)
    ui_box("ui_button_gold", MUSTARD, w=20, h=16)
    ui_box("ui_button_gold_hover", YELLOW, w=20, h=16)
    ui_box("ui_button_navy", NAVY_M, edge="#121a30", w=20, h=16)
    ui_box("ui_button_navy_hover", lt(NAVY_M, 0.15), edge="#121a30", w=20, h=16)
    ui_paper()
    build_v3()
    build_v4()

    if len(sys.argv) > 1:
        contact_sheet(sys.argv[1])
    print("sprites:", len(SHEET))


def contact_sheet(path):
    scale = 3
    pad = 10
    cols_w = 1600
    x = y = pad
    row_h = 0
    placed = []
    for name, im in SHEET:
        if name.startswith(("ui_", "room_", "menu_bg", "drawer_inside")):
            continue
        w, h = im.size[0] * scale, im.size[1] * scale
        if x + w > cols_w:
            x = pad
            y += row_h + pad
            row_h = 0
        placed.append((im, x, y, w, h))
        x += w + pad
        row_h = max(row_h, h)
    sheet = Image.new("RGBA", (cols_w, y + row_h + pad), C("#e8c9a0"))
    for im, x, y, w, h in placed:
        sheet.alpha_composite(im.resize((w, h), Image.NEAREST), (x, y))
    sheet.save(path)


if __name__ == "__main__":
    main()
