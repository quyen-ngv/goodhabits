"""Paints what stands and moves in the sceneries: homes, flowers, clouds...

    python tool/paint_things.py [name ...] [--out DIR]

Every thing is laid out as flat shapes lit from the upper left, then painted
over with the same brushes as the land (see paint_scenes.py), so that it
looks like a part of the picture. The pictures are in daylight; the app
gives them the light of the hour. All of them stand on the lower edge.
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

import paint_scenes as scenes
from paint_scenes import rgb

S = 384
GREEN, LEAF, DEEP = "5FA04E", "8CC665", "3F7A45"


def turn(points, angle, at):
    c, s = np.cos(angle), np.sin(angle)
    return [(at[0] + x * c - y * s, at[1] + x * s + y * c) for x, y in points]


def curve(*p, n=24):
    """Points along a Bezier curve through the control points [p]."""
    t = np.linspace(0, 1, n)[:, None]
    p = np.array(p, float)
    while len(p) > 1 and p.ndim == 2:
        p = np.repeat(p[:, None], n, 1)
    while len(p) > 1:
        p = p[:-1] * (1 - t) + p[1:] * t
    return [tuple(q) for q in p[0]]


class Thing(scenes.Scene):
    def __init__(self, name, size=S):
        scenes.W = scenes.H = self.s = size
        self.name = name
        self.rng = np.random.default_rng(sum(map(ord, name)))
        self.y, self.x = np.mgrid[0:size, 0:size].astype(float)
        self.u, self.v = self.x / size, self.y / size
        self.base = np.ones((size, size, 3)) * 0.8
        self.angle = np.zeros((size, size))
        self.fine = np.ones((size, size)) * 0.5
        self.alpha = np.zeros((size, size))

    # Shapes, all in parts of the picture from its upper left corner.

    def put(self, draw, light, dark=None, angle=0.0, part=1.0, soft=0.9, only=None, flat=False):
        big = Image.new("L", (self.s * 3, self.s * 3))
        draw(ImageDraw.Draw(big), self.s * 3)
        mask = np.asarray(big.resize((self.s, self.s), Image.BOX), float) / 255
        mask = nd.gaussian_filter(mask, soft)
        if only is not None:
            mask = mask * only
        rows, cols = np.where(mask > 0.3)
        if not len(rows):
            return mask
        a, b = rgb(light), rgb(dark or light)
        dx = (self.x - cols.mean()) / max(4, np.ptp(cols))
        dy = (self.y - rows.mean()) / max(4, np.ptp(rows))
        t = np.clip(0.5 + (0.3 if flat else 0.9) * (dy * 0.8 + dx * 0.55), 0, 1)
        color = a + (b - a) * t[..., None]
        m = (mask * part)[..., None]
        self.base = self.base * (1 - m) + color * m
        self.angle = np.where(mask > 0.5, angle, self.angle)
        self.alpha = np.maximum(self.alpha, mask * part)
        return mask

    def poly(self, points, *args, **more):
        return self.put(lambda d, k: d.polygon([(x * k, y * k) for x, y in points], fill=255), *args, **more)

    def oval(self, x, y, rx, ry, *args, lean=0.0, **more):
        a = np.linspace(0, 2 * np.pi, 48)
        points = turn(list(zip(np.cos(a) * rx, np.sin(a) * ry)), lean, (x, y))
        return self.poly(points, *args, **more)

    def line(self, points, width, *args, **more):
        def draw(d, k):
            p = [(x * k, y * k) for x, y in points]
            d.line(p, fill=255, width=max(1, int(width * k)), joint="curve")
            r = width * k / 2
            for x, y in (p[0], p[-1]):
                d.ellipse((x - r, y - r, x + r, y + r), fill=255)
        return self.put(draw, *args, **more)

    def petal(self, at, length, width, angle, light, dark, tip=0.62):
        """One petal from [at] outwards; [angle] 0 points up."""
        side = curve((0, 0), (width, -length * 0.25), (width * 1.1, -length * tip), (0, -length))
        points = side + [(-x, y) for x, y in reversed(side)]
        return self.poly(turn(points, angle, at), light, dark, angle=angle + np.pi / 2)

    def shade(self, mask, points, part=0.35, color="4B3F66"):
        """Shadow on what is already there, never outside it."""
        before = self.alpha.copy()
        self.poly(points, color, part=part, soft=5, only=mask)
        self.alpha = before

    # --- Flowers ---------------------------------------------------------

    def stem(self, top, bend=0.03, leaves=((0.80, -1, 0.17), (0.70, 1, 0.14)), width=0.022):
        foot = (0.5, 0.985)
        line = curve(foot, (0.5 - bend, 0.8), (0.5 + bend, 0.6), top)
        for y, side, size in leaves:
            x = 0.5 + side * 0.005
            self.petal((x, y), size, size * 0.24, side * 1.0, LEAF, DEEP, 0.5)
        self.line(line, width, GREEN, DEEP, angle=np.pi / 2)

    def round_petals(self, at, count, reach, length, width, light, dark, turned=0.0, tip=0.72):
        # The petals behind first, and the front ones a little shorter.
        order = sorted(range(count), key=lambda i: -np.cos(turned + i * 2 * np.pi / count))
        for i in order:
            a = turned + i * 2 * np.pi / count
            shade = self.rng.uniform(0, 0.25)
            lit = "".join(f"{int(c * 255):02X}" for c in rgb(light) * (1 - shade) + rgb(dark) * shade)
            start = (at[0] + np.sin(a) * reach, at[1] - np.cos(a) * reach * 0.9)
            self.petal(start, length * (1 - 0.10 * (np.cos(a) < 0)), width, a, lit, dark, tip)

    def daisy(self):
        self.stem((0.51, 0.36))
        at = (0.51, 0.30)
        self.round_petals(at, 11, 0.03, 0.20, 0.046, "FFFDF6", "F3DDBE")
        self.oval(*at, 0.072, 0.064, "FFD65A", "EE9F2D")

    def cosmos(self):
        self.stem((0.48, 0.36), -0.04, ((0.84, 1, 0.16), (0.66, -1, 0.15)), 0.018)
        at = (0.48, 0.30)
        self.round_petals(at, 8, 0.02, 0.22, 0.074, "FFA3CC", "E85E9E", 0.2, 0.9)
        self.oval(*at, 0.048, 0.044, "FFE27A", "F0A53A")

    def tulip(self):
        for side, size in ((-1, 0.44), (1, 0.38)):
            self.petal((0.5, 0.985), size, 0.045, side * 0.34, LEAF, DEEP, 0.5)
        self.stem((0.5, 0.44), 0.01, ())
        for lean, light, dark in ((-0.36, "FF8C8C", "DD4560"), (0.36, "F9737F", "CF3A58"), (0.0, "FFA79B", "EC5A6C")):
            self.petal((0.5, 0.47), 0.33, 0.115, lean, light, dark, 0.42)

    def forgetMeNot(self):
        self.stem((0.50, 0.42), 0.02, ((0.82, -1, 0.17), (0.74, 1, 0.16)), 0.018)
        for x, y, r in ((0.35, 0.36, 0.9), (0.64, 0.38, 0.85), (0.50, 0.23, 1.0), (0.50, 0.44, 0.8)):
            self.line(curve((0.5, 0.60), (0.5, 0.5), (x, y)), 0.013, GREEN, DEEP)
            self.round_petals((x, y), 5, 0.032 * r, 0.085 * r, 0.050 * r, "9CCBFF", "4D8FEA", 0.3, 0.7)
            self.oval(x, y, 0.026 * r, 0.024 * r, "FFF0A0", "F5B93C")

    def sunflower(self):
        self.stem((0.5, 0.36), 0.02, ((0.84, -1, 0.22), (0.70, 1, 0.20)), 0.030)
        at = (0.5, 0.28)
        self.round_petals(at, 15, 0.07, 0.19, 0.042, "FFCB3D", "EE8E1B", 0.1, 0.5)
        self.round_petals(at, 13, 0.06, 0.15, 0.038, "FFDC66", "F5A524", 0.3, 0.5)
        self.oval(*at, 0.102, 0.096, "A8602C", "5E3014")
        self.oval(at[0] - 0.015, at[1] - 0.018, 0.045, 0.040, "C07A3A", "8A4B20")

    def moonflower(self):
        self.stem((0.51, 0.38), 0.05, ((0.80, 1, 0.19), (0.68, -1, 0.17)), 0.020)
        at = (0.51, 0.30)
        self.round_petals(at, 6, 0.0, 0.25, 0.098, "CFC0FF", "8C6FE6", 0.5, 0.5)
        self.round_petals(at, 6, 0.0, 0.15, 0.040, "F3EDFF", "C5B2FA", 0.5, 0.5)
        self.oval(*at, 0.032, 0.030, "FFFBE6", "FFE08A")

    def sprout(self):
        self.soil()
        self.line(curve((0.5, 0.93), (0.49, 0.82), (0.5, 0.72)), 0.026, GREEN, DEEP, angle=np.pi / 2)
        self.petal((0.5, 0.74), 0.21, 0.062, -0.95, "A5DB78", GREEN, 0.5)
        self.petal((0.5, 0.74), 0.19, 0.058, 0.95, "8FCE6A", DEEP, 0.5)

    def bud(self):
        self.soil()
        self.line(curve((0.5, 0.93), (0.47, 0.75), (0.5, 0.52)), 0.024, GREEN, DEEP, angle=np.pi / 2)
        for y, side, size in ((0.82, -1, 0.20), (0.72, 1, 0.18), (0.62, -1, 0.13)):
            self.petal((0.495, y), size, size * 0.26, side * 0.95, LEAF, DEEP, 0.5)
        self.petal((0.5, 0.56), 0.20, 0.072, 0.0, "FFD3C6", "EE8F98", 0.4)
        self.petal((0.5, 0.57), 0.12, 0.050, -0.35, "96CC6E", DEEP, 0.4)
        self.petal((0.5, 0.57), 0.12, 0.050, 0.35, "7FBA5E", DEEP, 0.4)

    def soil(self):
        self.oval(0.5, 0.945, 0.17, 0.045, "B98A5E", "7E5638")
        self.oval(0.46, 0.925, 0.09, 0.022, "CFA377", "B98A5E")

    # --- Homes -----------------------------------------------------------

    def grass_foot(self, left, right, y=0.975, count=15):
        """Blades before the foot of a thing, which root it to the ground."""
        for x in np.linspace(left, right, count):
            x += self.rng.uniform(-0.015, 0.015)
            self.petal((x, y + 0.02), self.rng.uniform(0.05, 0.10), 0.011, self.rng.uniform(-0.45, 0.45), "A4D070", "66A050", 0.4)

    def home_tent(self):
        top = (0.50, 0.17)
        left = curve(top, (0.36, 0.56), (0.08, 0.96))
        right = curve(top, (0.64, 0.56), (0.92, 0.96))
        body = self.poly(left + [(0.92, 0.96)] + right[::-1], "FFB45E", "E8683A", angle=1.1)
        for x0, x1, tone in ((0.19, 0.29, "FFE9C4"), (0.71, 0.81, "F7CFA0")):
            self.poly([top, (x0, 0.96), (x1, 0.96)], tone, tone, angle=1.2, only=body, part=0.9)
        self.shade(body, [top, (0.66, 0.97), (0.95, 0.97)], 0.20)
        door = self.poly([(0.50, 0.42)] + curve((0.5, 0.42), (0.44, 0.7), (0.35, 0.96)) + curve((0.65, 0.96), (0.56, 0.7), (0.5, 0.42)), "8A4630", "5A2C2E", angle=1.4)
        self.oval(0.50, 0.93, 0.10, 0.09, "FFD27A", "D98448", only=door, part=0.8, soft=6)
        self.poly(curve((0.50, 0.42), (0.43, 0.7), (0.35, 0.96)) + [(0.28, 0.96)], "FFF0D2", "F0B680", angle=1.8)
        self.poly(curve((0.50, 0.42), (0.57, 0.7), (0.65, 0.96)) + [(0.72, 0.96)], "FBD9AE", "DD9560", angle=1.3)
        self.line([(0.5, 0.19), (0.5, 0.05)], 0.016, "9A6A42", "6E4830", angle=1.5)
        self.poly([(0.505, 0.05), (0.66, 0.085), (0.505, 0.13)], "7C6BFF", "5240D6")
        self.grass_foot(0.06, 0.94)

    def home_mushroom(self):
        stem = self.poly(curve((0.33, 0.50), (0.35, 0.75), (0.26, 0.97)) + curve((0.74, 0.97), (0.65, 0.75), (0.67, 0.50)), "FFF6DF", "DDBB92", angle=1.5)
        self.shade(stem, [(0.3, 0.48), (0.7, 0.48), (0.7, 0.58), (0.3, 0.58)], 0.45)
        cap = self.poly(curve((0.05, 0.53), (0.06, 0.06), (0.50, 0.06)) + curve((0.50, 0.06), (0.94, 0.06), (0.95, 0.53)) + curve((0.95, 0.53), (0.5, 0.64), (0.05, 0.53)), "FF7B6B", "C9303C", angle=0.4)
        for x, y, rx, ry in ((0.27, 0.34, 0.07, 0.06), (0.53, 0.19, 0.08, 0.06), (0.75, 0.37, 0.065, 0.06), (0.47, 0.43, 0.055, 0.042), (0.13, 0.47, 0.035, 0.03)):
            self.oval(x, y, rx, ry, "FFFDF4", "F7D9C8", only=cap)
        self.poly([(0.42, 0.97)] + curve((0.42, 0.80), (0.42, 0.68), (0.50, 0.68)) + curve((0.50, 0.68), (0.58, 0.68), (0.58, 0.80)) + [(0.58, 0.97)], "B77341", "77431F", angle=1.5)
        self.oval(0.555, 0.84, 0.011, 0.011, "FFE08A")
        self.oval(0.645, 0.72, 0.035, 0.040, "FFE38F", "F4AE4C")
        self.grass_foot(0.22, 0.80)

    def home_cabin(self):
        self.poly([(0.66, 0.13), (0.76, 0.13), (0.76, 0.45), (0.66, 0.38)], "B98A78", "7E5A58", angle=1.5)
        wall = self.poly([(0.15, 0.50), (0.85, 0.50), (0.85, 0.97), (0.15, 0.97)], "E2A565", "B06E38")
        for y in np.arange(0.56, 0.96, 0.068):
            self.line([(0.15, y), (0.85, y)], 0.008, "94582E", only=wall, part=0.6)
        self.shade(wall, [(0.15, 0.49), (0.85, 0.49), (0.85, 0.60), (0.15, 0.56)], 0.45)
        roof = self.poly([(0.50, 0.14), (0.97, 0.53), (0.90, 0.58), (0.10, 0.58), (0.03, 0.53)], "C9614A", "8E3636", angle=0.1)
        for y, half in ((0.30, 0.21), (0.40, 0.33), (0.50, 0.45)):
            self.line(curve((0.5 - half, y), (0.5, y + 0.02), (0.5 + half, y)), 0.010, "7C2F30", only=roof, part=0.55)
        self.poly([(0.24, 0.97), (0.24, 0.70), (0.41, 0.70), (0.41, 0.97)], "8D5630", "5B3219", angle=1.5)
        self.oval(0.375, 0.84, 0.012, 0.012, "FFE08A")
        self.poly([(0.54, 0.66), (0.76, 0.66), (0.76, 0.84), (0.54, 0.84)], "FFF1D2", "E9C692")
        self.poly([(0.56, 0.68), (0.74, 0.68), (0.74, 0.82), (0.56, 0.82)], "FFE593", "F6B350")
        self.line([(0.65, 0.68), (0.65, 0.82)], 0.012, "FFF1D2")
        self.line([(0.56, 0.75), (0.74, 0.75)], 0.012, "FFF1D2")
        self.grass_foot(0.10, 0.92)

    def crown(self, spots, dark, light, count=9):
        for x, y, r in spots:
            for _ in range(count):
                a, d = self.rng.uniform(0, 6.3), self.rng.uniform(0, 1) ** 0.6
                px, py = x + np.cos(a) * d * r * 0.7, y + np.sin(a) * d * r * 0.6
                t = np.clip((py - y) / r * 0.7 + 0.5 + self.rng.uniform(-0.15, 0.15), 0, 1)
                c = rgb(light) * (1 - t) + rgb(dark) * t
                code = "".join(f"{int(v * 255):02X}" for v in c)
                low = "".join(f"{int(v * 255):02X}" for v in c * 0.86)
                self.oval(px, py, r * 0.55, r * 0.46, code, low, soft=2.2, angle=a)

    def home_treehouse(self):
        self.crown(((0.22, 0.34, 0.19), (0.79, 0.35, 0.18), (0.50, 0.25, 0.19)), "3F8048", "8CCB63")
        self.poly(curve((0.42, 0.45), (0.43, 0.82), (0.32, 0.97)) + curve((0.68, 0.97), (0.57, 0.82), (0.58, 0.45)), "A87650", "6B452F", angle=1.5)
        wall = self.poly([(0.27, 0.36), (0.73, 0.36), (0.73, 0.63), (0.27, 0.63)], "F0BC78", "C07F44", angle=1.5)
        self.shade(wall, [(0.27, 0.35), (0.73, 0.35), (0.73, 0.43), (0.27, 0.43)], 0.4)
        self.poly([(0.50, 0.12), (0.82, 0.39), (0.18, 0.39)], "E0705A", "A03C3E", angle=0.2)
        self.poly([(0.17, 0.61), (0.83, 0.61), (0.83, 0.665), (0.17, 0.665)], "9A6840", "694226")
        self.oval(0.41, 0.49, 0.062, 0.062, "FFE593", "F6B350")
        self.line([(0.41, 0.43), (0.41, 0.55)], 0.010, "FFF1D2")
        self.poly([(0.55, 0.62), (0.55, 0.45), (0.66, 0.45), (0.66, 0.62)], "8D5630", "5B3219", angle=1.5)
        for x in (0.70, 0.79):
            self.line([(x, 0.66), (x, 0.96)], 0.012, "E6C48C", "B98E58", angle=1.5)
        for y in (0.72, 0.79, 0.86, 0.93):
            self.line([(0.70, y), (0.79, y)], 0.012, "E6C48C", "B98E58")
        self.crown(((0.12, 0.46, 0.09), (0.88, 0.47, 0.09)), "4C8E4E", "9AD36C", 6)
        self.grass_foot(0.26, 0.86)

    def home_igloo(self):
        dome = self.poly([(0.5 - 0.44 * np.cos(a), 0.96 - 0.66 * np.sin(a)) for a in np.linspace(0, np.pi, 50)], "FFFFFF", "A9CDEB", angle=0.3)
        for row, y in enumerate((0.80, 0.64, 0.49)):
            self.line(curve((0.02, y + 0.03), (0.5, y - 0.03), (0.98, y + 0.03)), 0.009, "8FB6DC", only=dome, part=0.7)
            for x in np.arange(0.10 + 0.08 * (row % 2), 0.95, 0.17):
                self.line([(x, y), (0.5 + (x - 0.5) * 1.04, y + 0.155)], 0.009, "8FB6DC", only=dome, part=0.6)
        self.poly([(0.30, 0.97)] + [(0.5 - 0.20 * np.cos(a), 0.78 - 0.18 * np.sin(a)) for a in np.linspace(0, np.pi, 30)] + [(0.70, 0.97)], "F2FAFF", "9DC4E6", angle=1.2)
        door = self.poly([(0.37, 0.97)] + [(0.5 - 0.13 * np.cos(a), 0.80 - 0.12 * np.sin(a)) for a in np.linspace(0, np.pi, 30)] + [(0.63, 0.97)], "54789E", "2F4C74", angle=1.4)
        self.oval(0.5, 0.94, 0.09, 0.10, "FFD48A", "E79A58", only=door, part=0.8, soft=7)
        for x in np.linspace(0.06, 0.94, 9):
            self.oval(x, 0.965, 0.07, 0.022, "FFFFFF", "C6DEF2")

    # --- What the story brings -------------------------------------------

    def fence(self):
        """A stretch of low fence; the next one joins it on the right."""
        for y in (0.66, 0.82):
            self.poly([(0, y - 0.022), (1, y - 0.030), (1, y + 0.022), (0, y + 0.028)], "F3DDB8", "C79F72")
        for x in (0.10, 0.30, 0.50, 0.70, 0.90):
            x += self.rng.uniform(-0.01, 0.01)
            top = 0.52 + self.rng.uniform(-0.02, 0.02)
            self.poly([(x - 0.045, 0.98), (x - 0.045, top + 0.05), (x, top), (x + 0.045, top + 0.05), (x + 0.045, 0.98)], "FFF3DA", "D3AC80", angle=1.5)
        self.grass_foot(0.02, 0.98, count=18)

    def lantern(self):
        self.line(curve((0.40, 0.98), (0.39, 0.5), (0.42, 0.10)), 0.030, "A87650", "6B452F", angle=1.5)
        self.line(curve((0.42, 0.13), (0.55, 0.06), (0.66, 0.15)), 0.024, "A87650", "6B452F")
        self.line([(0.66, 0.15), (0.66, 0.22)], 0.010, "6B452F")
        self.oval(0.66, 0.34, 0.125, 0.115, "FFB05E", "E1543C", angle=0.2)
        for dx in (-0.06, 0.0, 0.06):
            self.line(curve((0.66 + dx * 0.5, 0.23), (0.66 + dx * 1.9, 0.34), (0.66 + dx * 0.5, 0.45)), 0.007, "C23F33", part=0.6)
        self.oval(0.66, 0.335, 0.055, 0.060, "FFF0B8", "FFD072", part=0.8, soft=5)
        for y in (0.225, 0.455):
            self.poly([(0.61, y - 0.014), (0.71, y - 0.014), (0.71, y + 0.014), (0.61, y + 0.014)], "8D5630", "5B3219")
        self.line([(0.66, 0.47), (0.66, 0.56)], 0.014, "F7C04A", "D98A2B", angle=1.5)
        self.grass_foot(0.32, 0.50, count=6)

    def signpost(self):
        """A plank on a post, pointing the way; the app writes on the plank."""
        self.poly(curve((0.455, 0.98), (0.462, 0.5), (0.458, 0.10)) + curve((0.535, 0.10), (0.532, 0.5), (0.542, 0.98)), "B98258", "70482F", angle=1.5)
        plank = self.poly([(0.045, 0.215), (0.30, 0.200), (0.80, 0.180), (0.965, 0.330), (0.815, 0.490), (0.40, 0.505), (0.055, 0.495), (0.075, 0.36)], "F6DDB0", "D2A26C", angle=0.05)
        for y, x0, x1 in ((0.262, 0.10, 0.56), (0.440, 0.34, 0.78), (0.462, 0.10, 0.28), (0.240, 0.64, 0.79)):
            self.line(curve((x0, y), ((x0 + x1) / 2, y - 0.012), (x1, y - 0.004)), 0.007, "B07F4C", part=0.45, only=plank)
        self.shade(plank, [(0.05, 0.470), (0.40, 0.482), (0.82, 0.464), (0.97, 0.33), (0.83, 0.52), (0.04, 0.53)], 0.30)
        for x, y in ((0.492, 0.238), (0.500, 0.462)):
            self.oval(x, y, 0.014, 0.014, "9A6A44", "5E3B25")
        self.grass_foot(0.33, 0.67, count=12)

    def blossom(self):
        self.poly(curve((0.45, 0.50), (0.47, 0.80), (0.38, 0.98)) + curve((0.64, 0.98), (0.55, 0.80), (0.57, 0.50)), "9A7060", "5F4046", angle=1.5)
        for a, b in (((0.50, 0.62), (0.25, 0.40)), ((0.52, 0.60), (0.78, 0.38))):
            self.line(curve(a, ((a[0] + b[0]) / 2, 0.52), b), 0.035, "8D6557", "5F4046", angle=0.8)
        self.crown(((0.22, 0.38, 0.19), (0.79, 0.37, 0.19), (0.37, 0.23, 0.20), (0.64, 0.22, 0.20), (0.50, 0.38, 0.19)), "E8799F", "FFD6E2", 11)
        for _ in range(34):
            a, d = self.rng.uniform(0, 6.3), self.rng.uniform(0, 1) ** 0.5
            self.oval(0.5 + np.cos(a) * d * 0.40, 0.32 + np.sin(a) * d * 0.24, 0.014, 0.012, "FFF4F6", "FFE0EA")
        self.grass_foot(0.34, 0.68, count=8)

    def grass(self):
        for i, x in enumerate(np.linspace(0.16, 0.84, 17)):
            x += self.rng.uniform(-0.03, 0.03)
            tall = self.rng.uniform(0.30, 0.62) * (1 - abs(x - 0.5) * 0.9)
            light, dark = (("A9D873", "5E9C4C"), ("8AC763", "4B8A48"))[i % 2]
            self.petal((x, 1.0), tall, 0.026, (x - 0.5) * 1.3 + self.rng.uniform(-0.15, 0.15), light, dark, 0.35)

    def butterfly(self):
        """Seen from above, wings open; the app folds it."""
        for side in (-1, 1):
            self.petal((0.5, 0.54), 0.46, 0.19, side * 0.85, "FFC46B", "F0813F", 0.75)
            self.petal((0.5, 0.56), 0.32, 0.15, side * 2.15, "FFD98F", "F39A4C", 0.75)
            self.oval(0.5 + side * 0.27, 0.34, 0.045, 0.040, "FFF3D0")
            self.oval(0.5 + side * 0.20, 0.69, 0.032, 0.032, "FFF3D0")
        self.line([(0.5, 0.40), (0.5, 0.74)], 0.050, "6B4632", "3F2A2A", angle=1.5)

    def cloud(self):
        puffs = ((0.20, 0.64, 0.12), (0.36, 0.52, 0.17), (0.56, 0.46, 0.19), (0.74, 0.56, 0.15), (0.86, 0.66, 0.09), (0.48, 0.64, 0.16))
        for x, y, r in puffs:
            self.oval(x, y, r * 1.1, r * 0.86, "FFFFFF", "C9CFE0", soft=7)
        self.alpha = nd.gaussian_filter(self.alpha, 7) * np.clip((0.76 - self.v) / 0.14, 0, 1) * 0.9

    def puff(self):
        self.oval(0.5, 0.5, 0.28, 0.25, "FFFFFF", "D6D6E2", soft=12)
        self.alpha = nd.gaussian_filter(self.alpha, 16)

    # White ones, which take their colour from the month.

    def petal_one(self):
        self.petal((0.5, 0.86), 0.72, 0.30, 0.0, "FFFFFF", "D8D8D8", 0.8)

    def leaf(self):
        self.petal((0.5, 0.95), 0.88, 0.26, 0.0, "FFFFFF", "C8C8C8", 0.5)
        self.line([(0.5, 0.95), (0.5, 0.22)], 0.03, "B4B4B4", angle=1.5)

    def flake(self):
        self.oval(0.5, 0.5, 0.30, 0.30, "FFFFFF", "EDF0F6", soft=10)
        self.alpha = nd.gaussian_filter(self.alpha, 9)

    # --- Icons -----------------------------------------------------------

    def icon_bell(self):
        self.oval(0.5, 0.885, 0.085, 0.075, "E98A3C", "B65A24")
        side = curve((0.10, 0.80), (0.24, 0.70), (0.18, 0.18), (0.5, 0.15))
        self.poly(side + [(1 - x, y) for x, y in reversed(side)], "FFE07F", "EFA02E", angle=1.4)
        self.line([(0.13, 0.79), (0.87, 0.79)], 0.11, "FFCB57", "DF8A2A")
        self.line(curve((0.32, 0.64), (0.31, 0.36), (0.42, 0.27)), 0.055, "FFF6CF", angle=1.3)
        self.line(curve((0.42, 0.16), (0.42, 0.06), (0.58, 0.06), (0.58, 0.16)), 0.055, "E0902F", "C26F22")

    def icon_wallet(self):
        box = lambda a, b, c, d, r: lambda draw, k: draw.rounded_rectangle((a * k, b * k, c * k, d * k), r * k, fill=255)
        self.put(box(0.20, 0.16, 0.80, 0.46, 0.05), "BFE7C4", "77BE8C", angle=0.1)
        self.put(box(0.28, 0.09, 0.86, 0.40, 0.05), "FFE9A8", "F0BE58", angle=0.1)
        body = self.put(box(0.08, 0.26, 0.92, 0.88, 0.13), "E59A68", "A85A3C", angle=0.05)
        self.shade(body, [(0.08, 0.74), (0.92, 0.66), (0.92, 0.9), (0.08, 0.9)], 0.18)
        self.put(box(0.62, 0.47, 0.96, 0.69, 0.10), "C97B50", "8F4A33", angle=0.05)
        self.oval(0.735, 0.58, 0.045, 0.045, "FFE49A", "F0B34A")
        self.line([(0.17, 0.345), (0.80, 0.345)], 0.022, "F8CBA0", angle=0.0)

    def icon_gear(self):
        at = (0.5, 0.5)
        for i in range(8):
            a = i * np.pi / 4 + 0.2
            tooth = [(-0.085, -0.28), (-0.065, -0.45), (0.065, -0.45), (0.085, -0.28)]
            self.poly(turn(tooth, a, at), "C3D5EE", "8499C4", angle=a)
        self.oval(*at, 0.335, 0.335, "D9E7F8", "8296C4", angle=0.5)
        self.oval(*at, 0.215, 0.215, "9FB3D8", "7186B6", angle=0.5)
        self.oval(*at, 0.135, 0.135, "4D5C93", "5E6FA8")
        self.line(curve((0.27, 0.42), (0.32, 0.26), (0.48, 0.23)), 0.045, "FAFDFF", angle=-0.7)

    def icon_flame(self):
        outer = curve((0.5, 0.97), (0.06, 0.97), (0.06, 0.58), (0.34, 0.40)) + curve((0.34, 0.40), (0.46, 0.30), (0.42, 0.14), (0.50, 0.03)) + curve((0.50, 0.03), (0.62, 0.22), (0.92, 0.42), (0.90, 0.68)) + curve((0.90, 0.68), (0.88, 0.90), (0.70, 0.97), (0.5, 0.97))
        self.poly(outer, "FFA04D", "EE5A3A", angle=1.4)
        inner = curve((0.5, 0.94), (0.24, 0.94), (0.24, 0.72), (0.42, 0.60)) + curve((0.42, 0.60), (0.52, 0.52), (0.50, 0.44), (0.52, 0.36)) + curve((0.52, 0.36), (0.62, 0.52), (0.76, 0.62), (0.75, 0.76)) + curve((0.75, 0.76), (0.74, 0.90), (0.62, 0.94), (0.5, 0.94))
        self.poly(inner, "FFE58A", "FFC04A", angle=1.4)

    def icon_leaf(self):
        self.line(curve((0.5, 0.98), (0.52, 0.8), (0.49, 0.56)), 0.06, GREEN, DEEP, angle=1.5)
        self.petal((0.49, 0.66), 0.54, 0.20, -0.95, "B9E67E", "5FAE52", 0.55)
        self.petal((0.50, 0.60), 0.60, 0.21, 0.72, "D2F29A", "74BC58", 0.55)

    def icon_star(self):
        points = []
        for i in range(10):
            a, r = i * np.pi / 5, (0.47, 0.235)[i % 2]
            points.append((0.5 + np.sin(a) * r, 0.53 - np.cos(a) * r))
        self.poly(points, "FFEE9C", "F3A935", angle=0.8)
        for a, b in zip(points, points[1:] + points[:1]):
            self.line([a, b], 0.075, "FFE082", "F0A534", angle=0.8)
        self.oval(0.42, 0.43, 0.07, 0.05, "FFFBE0", lean=-0.5)

    def icon_cookie(self):
        self.oval(0.5, 0.5, 0.43, 0.42, "F2C489", "B8743F")
        for x, y, r in ((0.36, 0.34, 0.065), (0.62, 0.30, 0.05), (0.68, 0.54, 0.07), (0.44, 0.60, 0.06), (0.28, 0.56, 0.045), (0.56, 0.77, 0.05)):
            self.oval(x, y, r, r * 0.9, "7A4529", "54301F")

    # --- The brush -------------------------------------------------------

    def paint(self):
        getattr(self, self.name)()
        # The colours go on past the edge, so no stroke there turns grey.
        near = nd.distance_transform_edt(self.alpha < 0.5, return_distances=False, return_indices=True)
        self.base = self.base[near[0], near[1]]
        self.angle = self.angle[near[0], near[1]]
        k = self.s / 384
        where = (nd.gaussian_filter((self.alpha > 0.05) * 1.0, 5 * k) > 0.05) * 1.0
        canvas = nd.gaussian_filter(self.base, (2.4 * k, 2.4 * k, 0))
        self.stroke_over(canvas, 40 * k, 12 * k, 8 * k, where, 0.34, 0.050, 0.60)
        self.stroke_over(canvas, 22 * k, 6.5 * k, 5 * k, where, 0.30, 0.045, 0.62)
        gap = nd.gaussian_filter(np.abs(self.base - canvas).sum(2), 2)
        self.stroke_over(canvas, 12 * k, 4 * k, 3 * k, where * np.clip(gap * 7, 0, 1), 0.25, 0.03, 0.85)
        canvas = self.tooth(canvas)
        # The edge of a brush, not of a knife.
        rough = nd.gaussian_filter(self.rng.normal(size=self.alpha.shape), 2.2 * k)
        rough /= rough.std()
        alpha = nd.gaussian_filter(self.alpha, 1.3 * k)
        edge = 4 * alpha * (1 - alpha)
        alpha = np.clip(alpha + edge * rough * (0.02 if self.name in ("cloud", "puff", "flake") else 0.20), 0, 1)
        return np.dstack([canvas, alpha])


def strokes(size=384):
    """Nothing but brushwork, lighter and darker, to lay over the companion."""
    thing = Thing("strokes", size)
    thing.base[:] = 0.5
    thing.angle = thing.noise(150, 150, 2) * 1.1 + 0.6
    canvas = thing.base.copy()
    everywhere = np.ones((size, size))
    thing.stroke_over(canvas, 52, 22, 11, everywhere, 0.45, 0.34, 0.60)
    thing.stroke_over(canvas, 26, 11, 7, everywhere, 0.45, 0.24, 0.45)
    tone = canvas.mean(2) - 0.5
    tone = tone / tone.std() * 0.046 + 0.016 * nd.gaussian_filter(np.random.default_rng(2).normal(size=tone.shape), 0.8)
    alpha = np.clip(np.abs(tone), 0, 0.14)
    color = np.where(tone > 0, 1.0, 0.16)[..., None] * np.array([1, 0.96, 0.98])
    return np.dstack([np.clip(color, 0, 1), alpha])


NAMES = {
    **{n: 256 for n in "daisy cosmos tulip forgetMeNot sunflower moonflower sprout bud soil grass".split()},
    **{f"home_{n}": 384 for n in "tent mushroom cabin treehouse igloo".split()},
    "fence": 256, "signpost": 384, "lantern": 256, "blossom": 384, "cloud": 320, "strokes": 384,
    **{f"icon_{n}": 128 for n in "bell wallet gear flame leaf star cookie".split()},
    "butterfly": 128, "puff": 96, "petal_one": 64, "leaf": 64, "flake": 48,
}


def work(job):
    name, out = job
    size = NAMES[name]
    # Small ones are painted larger, for the brush to have room.
    big = max(size, 256)
    picture = strokes(big) if name == "strokes" else Thing(name, big).paint()
    image = Image.fromarray((np.clip(picture, 0, 1) * 255).astype(np.uint8), "RGBA")
    if big != size:
        image = image.resize((size, size), Image.LANCZOS)
    image.save(Path(out) / f"{name}.webp", quality=88, method=6)
    return name


if __name__ == "__main__":
    args = sys.argv[1:]
    out = "assets/things"
    if "--out" in args:
        at = args.index("--out")
        out = args[at + 1]
        del args[at : at + 2]
    Path(out).mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(4) as pool:
        for done in pool.map(work, [(name, out) for name in args or NAMES]):
            print(done, flush=True)
