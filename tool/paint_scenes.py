"""Paints the sceneries of the companion's world, stroke by stroke.

    python tool/paint_scenes.py [kind-phase ...] [--out DIR]

Needs numpy, scipy and pillow. Every picture is first laid out as soft
fields of colour, then painted over with thousands of brush strokes, large
ones first and finer ones where there is something to show, and last gets
the tooth of the paper. The same seed gives the same picture.

There is one sky for each part of the day, and for each land and part of
the day a picture of the land alone, clear above it, so the sun or the moon
can stand between the two.
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd
from scipy.interpolate import PchipInterpolator

from scene_lands import HOMES, PLACES, Lands

W, H = 1440, 900
KINDS = ["hills", "rice", "beach", "mountains", "city", *PLACES, *HOMES]
PHASES = ["morning", "day", "evening", "night"]


def rgb(code):
    return np.array([int(code[i : i + 2], 16) for i in (0, 2, 4)], float) / 255


SKY = {
    # Sky from top to horizon, lit and shaded side of the clouds, the haze
    # over far land, and what the hour does to a colour: (shade, tint, part).
    "morning": dict(
        sky=["76BDEE", "B2DCF3", "FFD8CB", "FFF0C6"],
        cloud=("FFF6EC", "F2CBD8"),
        haze="FADFD6",
        land=("FFFAF0", "FFDCA6", 0.10),
        light=("FFFBE6", "FFD98C"),
    ),
    "day": dict(
        sky=["58B4F0", "8BD0F7", "BFE8F8", "FFF4D2"],
        cloud=("FFFFFF", "CFE2F6"),
        haze="D3EEF2",
        land=("FFFFFF", "FFF2A8", 0.06),
        light=("FFFBE0", "FFE07A"),
    ),
    "evening": dict(
        sky=["6A60C6", "B07FD0", "FF9FA8", "FFD49C"],
        cloud=("FFD2B4", "A07FC8"),
        haze="E9A4B8",
        land=("E4CCDC", "7A5CB2", 0.17),
        light=("FFF1CF", "FFB873"),
    ),
    "night": dict(
        sky=["253A8C", "3B58B2", "6785D3", "A9BDF0"],
        cloud=("C8D5F8", "4359A2"),
        haze="8AA2DE",
        land=("A6B6E8", "3F5FB0", 0.25),
        light=("FFECCB", "FFCC96"),
    ),
}


class Scene(Lands):
    def __init__(self, kind, phase):
        self.kind, self.phase, self.look = kind, phase, SKY[phase]
        self.rng = np.random.default_rng(23)
        self.y, self.x = np.mgrid[0:H, 0:W].astype(float)
        self.u, self.v = self.x / W, self.y / H
        self.base = np.zeros((H, W, 3))
        self.angle = np.zeros((H, W))
        self.fine = np.zeros((H, W))
        # Where edges stay clear under the brush.
        self.sharp = np.zeros((H, W))

    # --- Tools -----------------------------------------------------------

    def noise(self, across, down=None, octaves=3):
        """Soft noise from -1 to 1 with patches that many pixels large."""
        down = down or across
        total, weight = np.zeros((H, W)), 0
        for octave in range(octaves):
            a, d = across / 2**octave, down / 2**octave
            grid = self.rng.normal(size=(int(H / d) + 4, int(W / a) + 4))
            yy = self.y / d + 1
            xx = self.x / a + 1
            part = nd.map_coordinates(grid, [yy, xx], order=2, mode="nearest")
            total += part / 2**octave
            weight += 1 / 2**octave
        return np.clip(total / weight / 0.9, -1.5, 1.5)

    def land_color(self, code):
        shade, tint, part = self.look["land"]
        c = rgb(code)
        # Fresher than the pigments above: more colour, and more light.
        c = np.clip((c.mean() + (c - c.mean()) * 1.55) * 1.13 + 0.02, 0, 1)
        c = c * rgb(shade)
        return c * (1 - part) + rgb(tint) * part

    def edge(self, points, rough=0.008, scale=120):
        """The top of a stretch of land, from heights evenly spaced."""
        xs = np.linspace(0, 1, len(points))
        line = PchipInterpolator(xs, points)(self.u[0])
        wobble = nd.gaussian_filter1d(self.rng.normal(size=W), scale / 6)
        wobble /= np.abs(wobble).max()
        return line + wobble * rough

    def below(self, edge, soft=3.0):
        return np.clip((self.y - edge[None, :] * H) / soft + 0.5, 0, 1)

    def lay(self, mask, color, angle=None, fine=None, at=...):
        """Colour where [mask] is, on the whole picture or its part [at]."""
        m = mask[..., None]
        self.base[at] = self.base[at] * (1 - m) + color * m
        self.sharp[at] = self.sharp[at] * (1 - mask)
        if angle is not None:
            self.angle[at] = np.where(mask > 0.5, angle, self.angle[at])
        if fine is not None:
            self.fine[at] = self.fine[at] * (1 - mask) + fine * mask

    def part(self, left, top, right, bottom):
        """The pixels between those edges, as far as they are in it."""
        return (
            slice(int(np.clip(top, 0, H - 1)), int(np.clip(bottom, 1, H)) + 1),
            slice(int(np.clip(left, 0, W - 1)), int(np.clip(right, 1, W)) + 1),
        )

    def land(self, edge, top, bottom, depth=0.25, haze=0.0, patches=0.5, fine=0.3):
        """Ground from [edge] down, from one colour to another in patches."""
        t = np.clip((self.v - edge[None, :]) / depth, 0, 1)
        t = np.clip(t + self.noise(260, 70) * 0.28 * patches, 0, 1)
        a, b = self.land_color(top), self.land_color(bottom)
        color = a + (b - a) * t[..., None]
        color *= 1 + 0.10 * patches * self.noise(90, 34)[..., None]
        color = color * (1 - haze) + rgb(self.look["haze"]) * haze
        slope = np.arctan(np.gradient(edge * H))
        angle = np.broadcast_to(nd.gaussian_filter1d(slope, 30), (H, W))
        self.lay(self.below(edge), color, angle, fine)

    def blob(self, cx, cy, rx, ry, rough=0.22, soft=0.10):
        """A soft uneven round shape, in parts of the picture's height."""
        a, b = rx * H * (1.4 + soft), ry * H * (1.4 + soft)
        at = self.part(cx * W - a, cy * H - b, cx * W + a, cy * H + b)
        dx = (self.x[at] - cx * W) / (rx * H)
        dy = (self.y[at] - cy * H) / (ry * H)
        around = np.arctan2(dy, dx)
        r = np.hypot(dx, dy)
        wave = sum(
            self.rng.normal() * np.sin(k * around + self.rng.uniform(0, 6.3)) / k
            for k in range(2, 8)
        )
        return at, np.clip((1 + rough * wave * 0.5 - r) / soft, 0, 1), dx, dy

    # --- The sky ---------------------------------------------------------

    def paint_sky(self):
        stops = np.array([rgb(c) for c in self.look["sky"]])
        bend = self.v / 0.72 + 0.10 * self.noise(620, 220) + 0.03 * self.noise(130, 50)
        at = np.clip(bend, 0, 1) * 3
        for c in range(3):
            self.base[..., c] = np.interp(at, [0, 1.1, 2.2, 3], stops[:, c])
        # Lighter and darker clouds of pigment.
        self.base *= 1 + 0.055 * self.noise(300, 120)[..., None]
        flow = self.noise(520, 300, 2)
        self.angle = flow * 0.9
        # Where nothing hides the stars.
        self.clear = np.ones((H, W))
        light, shade = (rgb(c) for c in self.look["cloud"])
        # High veils, hardly there.
        veil = np.clip(self.noise(520, 90, 4) * 1.1 - 0.15, 0, 1) * 0.42
        veil *= np.clip(1.25 - self.v * 1.6, 0, 1)
        self.lay(veil, light * 0.55 + self.base * 0.45)
        # Banks of cloud, far and low ones first.
        for cx, cy, size, part in (
            (0.10, 0.50, 0.15, 0.60),
            (0.52, 0.54, 0.12, 0.50),
            (0.93, 0.50, 0.17, 0.65),
            (0.30, 0.36, 0.11, 0.70),
            (0.02, 0.24, 0.17, 0.85),
            (0.72, 0.30, 0.13, 0.75),
            (1.00, 0.14, 0.13, 0.70),
        ):
            self.one_cloud(cx, cy, size * 1.22, part, light, shade)

    def one_cloud(self, cx, cy, size, part, light, shade):
        """A heap of soft puffs over a flat foot that melts away."""
        rng = self.rng
        puffs = []
        for _ in range(17):
            along = np.clip(rng.normal() * 0.72, -1.3, 1.3)
            r = size * rng.uniform(0.28, 0.55) * np.exp(-(along**2) * 0.28)
            puffs.append((cx + along * size * H / W * 1.35, cy - r * 0.55, r))
        puffs.sort(key=lambda p: -p[2])
        foot = np.clip((cy + size * 0.20 - self.v) / (size * 0.34), 0, 1)
        for px, py, r in puffs:
            at, mask, dx, dy = self.blob(px, py, r * 1.3, r, 0.30, 0.45)
            lit = np.clip(0.50 - dy * 0.50 - dx * 0.10, 0, 1)
            lit = np.clip(lit + 0.16 * self.grain_low[at], 0, 1)
            color = shade + (light - shade) * lit[..., None]
            mask = mask * foot[at] * part
            self.lay(mask, color, np.arctan2(dx, -dy) * 0.6, at=at)
            self.clear[at] *= 1 - mask

    # --- Things on the land ----------------------------------------------

    def tree(self, x, foot, tall, leaf="5E8463", light="A5B87C", trunk="6E5647"):
        """A round tree of overlapping dabs, lit from above."""
        w = tall * 0.045
        stem = (np.abs(self.x - x * W - (foot * H - self.y) * 0.03) < w * H) & (
            (self.y < foot * H) & (self.y > (foot - tall * 0.6) * H)
        )
        self.lay(nd.gaussian_filter(stem.astype(float), 1.5), self.land_color(trunk), np.pi / 2, 1)
        dark, bright = self.land_color(leaf), self.land_color(light)
        for _ in range(26):
            a, d = self.rng.uniform(0, 6.3), self.rng.uniform(0, 1) ** 0.6
            px = x + np.cos(a) * d * tall * 0.27 * H / W
            py = foot - tall * 0.64 + np.sin(a) * d * tall * 0.30
            at, mask, dx, dy = self.blob(px, py, tall * 0.16, tall * 0.14, 0.35, 0.25)
            up = np.clip((foot - tall * 0.52 - self.v[at]) / (tall * 0.40), 0, 1)
            lit = np.clip(up * 0.75 + 0.25 - dy * 0.22, 0, 1)
            self.lay(mask, dark + (bright - dark) * lit[..., None], dx * 0.8, 0.9, at)

    def dabs(self, edge, count, colors, lo=0.03, hi=0.24, size=0.0065):
        """Flowers, as nothing more than touches of the brush."""
        for _ in range(count):
            x = self.rng.uniform(0.0, 1.0)
            y = edge[int(x * (W - 1))] + lo + self.rng.uniform(0, 1) ** 1.3 * (hi - lo)
            if y > 0.99:
                continue
            r = size * self.rng.uniform(0.6, 1.3) * (0.55 + (y - edge.min()) * 2.2)
            color = self.land_color(colors[self.rng.integers(len(colors))])
            self.spots.append((x * W, y * H, r * H, color))

    # --- The five lands --------------------------------------------------

    def hills(self):
        self.land(self.edge([0.56, 0.50, 0.55, 0.47, 0.53], 0.012), "8FA9A6", "A9BDA4", 0.2, 0.55, 0.5, 0.1)
        self.land(self.edge([0.60, 0.64, 0.56, 0.61, 0.57], 0.008), "86A38B", "A7B98D", 0.18, 0.28)
        mid = self.edge([0.70, 0.64, 0.69, 0.66, 0.61], 0.006)
        self.land(mid, "9DB27F", "6F9272", 0.16, 0.10)
        for x, tall in ((0.76, 0.10), (0.81, 0.075), (0.25, 0.08), (0.30, 0.06)):
            self.tree(x, mid[int(x * W)] + 0.015, tall)
        near = self.edge([0.76, 0.73, 0.76, 0.75, 0.70], 0.005)
        self.land(near, "A3B77C", "5F8567", 0.26)
        self.tree(0.93, near[int(0.93 * W)] + 0.03, 0.27)
        self.dabs(near, 130, ["F4E3C4", "E9A79B", "F1C87F", "F7EFE0", "B7A3CC"])

    def rice(self):
        # Steep limestone hills in the mist, as in the north.
        for x, top, wide, haze in (
            (0.16, 0.42, 0.15, 0.66), (0.42, 0.47, 0.12, 0.70), (0.66, 0.40, 0.15, 0.66),
            (0.90, 0.44, 0.17, 0.62), (0.03, 0.48, 0.14, 0.48), (0.53, 0.50, 0.13, 0.50), (0.80, 0.50, 0.13, 0.48),
        ):
            d = np.abs(self.u[0] - x) / wide
            line = np.where(d < 1, top + (0.66 - top) * d**2.3, 0.9)
            line += self.edge([0, 0], 0.014, 60)
            self.land(line, "7C9A98", "A3B8A2", 0.28, haze, 0.6, 0.2)
        mist = np.exp(-(((self.v - 0.60) / 0.045) ** 2)) * (0.55 + 0.25 * self.noise(300, 60))
        self.lay(np.clip(mist, 0, 0.8), rgb(self.look["haze"]) * 0.7 + rgb(self.look["cloud"][0]) * 0.3)
        greens = [("B9BE7C", "93A96E"), ("A9B670", "7F9F68"), ("C4BF78", "93AA68"), ("A4B36C", "6C925F")]
        last = None
        for step in range(7):
            f = step / 6
            lift = 0.625 + 0.235 * f**1.12
            tilt = 0.028 * np.sin(step * 1.9)
            line = self.edge([lift + tilt, lift - 0.018, lift + 0.014, lift - tilt * 0.6, lift - 0.02 - tilt], 0.004 + 0.003 * f)
            top, bottom = greens[step % 4]
            self.land(line, top, bottom, 0.05 + 0.05 * f, 0.26 * (1 - f) ** 2, 0.5, 0.5)
            # The bank below each terrace, and the water that holds the sky.
            bank = self.below(line, 2) * (1 - self.below(line + 0.006 + 0.007 * f, 3))
            self.lay(bank * 0.75, self.land_color("5D7F58"), 0, 0.8)
            if step in (1, 3, 5):
                lo, hi = line + 0.014 + 0.010 * f, line + 0.026 + 0.022 * f
                water = self.below(lo, 3) * (1 - self.below(hi, 4))
                water *= np.clip(self.noise(420, 300, 2) * 2 + 0.35, 0, 1)
                self.lay(water * 0.8, rgb(self.look["sky"][2]) * 0.55 + rgb(self.look["sky"][1]) * 0.35 + 0.06, 0, 0.6)
            last = line
        for x, tall, y in ((0.90, 0.16, 0.74), (0.955, 0.12, 0.73), (0.06, 0.10, 0.70)):
            self.tree(x, y, tall, "4F7757", "93AA6C")
        self.dabs(last, 90, ["DCCB7A", "C6C67E", "F0E2B0"], 0.01, 0.15, 0.005)

    def beach(self):
        horizon = np.full(W, 0.555)
        far = self.edge([0.50, 0.535, 0.57, 0.57, 0.545, 0.515], 0.006)
        self.land(far, "86A2AE", "9FB6B4", 0.1, 0.52, 0.4, 0.2)
        t = np.clip((self.v - 0.555) / 0.24 + 0.16 * self.noise(420, 26), 0, 1)
        deep, shallow = self.land_color("4F8CA6"), self.land_color("A5D0C6")
        sea = deep + (shallow - deep) * t[..., None]
        sea = sea * 0.80 + rgb(self.look["sky"][2]) * 0.20
        self.lay(self.below(horizon, 2.5), sea, self.noise(300, 60, 1) * 0.06, 0.45)
        glint = np.clip(self.noise(110, 9, 2) * 1.8 - 0.75, 0, 1) * np.clip((self.v - 0.56) * 9, 0, 1)
        self.lay(glint * self.below(horizon) * 0.75, rgb(self.look["light"][0]) * 0.75 + sea * 0.25, 0, 0.8)
        shore = self.edge([0.79, 0.75, 0.765, 0.79, 0.775], 0.006, 240)
        for back, part in ((0.050, 0.55), (0.014, 0.9)):
            foam = self.below(shore - back, 5) * (1 - self.below(shore - back + 0.016, 9))
            foam *= np.clip(0.75 + self.noise(160, 90) * 0.7, 0, 1)
            self.lay(foam * part, rgb(self.look["cloud"][0]) * 0.9 + 0.05 * sea, 0, 0.7)
        self.land(shore, "CDB58F", "D9C097", 0.2, 0, 0.5)
        wet = self.below(shore, 3) * (1 - self.below(shore + 0.02, 14))
        self.lay(wet * 0.6, self.land_color("A58F78"))
        grass = self.edge([0.99, 1.02, 1.03, 0.93, 0.82], 0.014, 50)
        self.land(grass, "9AAC74", "5F8463", 0.14, 0, 0.7, 0.7)
        self.palm(0.925, 0.86, 0.50, -0.05)
        self.palm(0.975, 0.87, 0.36, -0.02)

    def palm(self, x, foot, tall, lean):
        rows = np.arange(int((foot - tall) * H), int(foot * H))
        stem = np.zeros((H, W))
        for row in rows:
            part = (foot * H - row) / (tall * H)
            cx = (x + lean * part**1.8) * W
            half = (0.011 - 0.005 * part) * H
            stem[row, max(0, int(cx - half)) : int(cx + half) + 1] = 1
        self.lay(nd.gaussian_filter(stem, 1.3), self.land_color("7A6150"), 1.5, 1)
        tx, ty = (x + lean) * W, (foot - tall) * H
        for index, a in enumerate(np.linspace(-3.5, 0.45, 11)):
            reach = tall * H * self.rng.uniform(0.34, 0.46)
            leaf = np.zeros((H, W))
            for s in np.linspace(0, 1, 90):
                px = tx + np.cos(a) * reach * s
                py = ty + np.sin(a) * reach * s * 0.75 + reach * 0.62 * s**2.2
                half = reach * 0.10 * np.sin(np.pi * min(1, s * 0.92 + 0.08)) + 1
                y0, x0 = int(py), int(px)
                if 0 <= x0 < W:
                    leaf[max(0, int(y0 - half * 0.5)) : max(0, int(y0 + half)) + 1, x0 : x0 + 4] = 1
            color = self.land_color("5C8560" if index % 2 else "86A56B")
            self.lay(np.clip(nd.gaussian_filter(leaf, 2) * 1.3, 0, 1), color, np.arctan2(np.sin(a) + 0.7, np.cos(a)), 1)

    def mountains(self):
        for peaks, rock, haze in (
            (((0.10, 0.40, 0.26), (0.50, 0.42, 0.24), (0.97, 0.39, 0.28)), "8698B4", 0.52),
            (((0.26, 0.34, 0.30), (0.74, 0.30, 0.34)), "6F84A6", 0.24),
        ):
            line = np.full(W, 0.9)
            for x, top, wide in peaks:
                d = np.abs(self.u[0] - x) / wide
                line = np.minimum(line, top + (0.68 - top) * d**0.92)
            line = nd.gaussian_filter1d(line, 3) + self.edge([0, 0], 0.016, 46)
            mask = self.below(line)
            self.land(line, rock, "8FA6A8", 0.42, haze, 0.7, 0.55)
            # Light falls on one flank; the other lies in blue shade.
            side = np.zeros((H, W))
            for x, top, wide in peaks:
                near = np.clip(1 - np.abs(self.u - x) / wide, 0, 1)
                ridge = x + 0.030 * np.sin((self.v - top) * 34) * np.clip((self.v - top) * 5, 0, 1)
                side = np.where(near > 0.02, np.clip((self.u - ridge) * 60, -1, 1) * np.minimum(1, near * 3), side)
            flank = np.clip(side + 0.4 * self.noise(70, 120), 0, 1) * mask
            dark = self.land_color("51658C") * (1 - haze) + rgb(self.look["haze"]) * haze
            self.lay(flank * 0.55, dark, 1.0)
            # Snow, deeper in the gullies.
            depth = self.v - line[None, :]
            tops = np.clip(0.56 - line[None, :], 0, 1)
            snow = np.clip((tops * 0.62 + 0.05 * self.noise(44, 130) - depth) * 40, 0, 1) * mask * (tops > 0)
            white = self.land_color("F6F1EA") * 0.96 + 0.03
            shade = self.land_color("A9BAD6")
            part = np.clip(flank * 1.1, 0, 1)[..., None]
            white = white * (1 - part) + shade * part
            self.lay(snow, white * (1 - haze * 0.5) + rgb(self.look["haze"]) * haze * 0.5, 1.0, 0.8)
        mist = np.exp(-(((self.v - 0.62) / 0.05) ** 2)) * (0.5 + 0.3 * self.noise(300, 60))
        self.lay(np.clip(mist, 0, 0.75), rgb(self.look["haze"]) * 0.75 + rgb(self.look["cloud"][0]) * 0.25)
        for lift, tall, color, haze in ((0.655, 0.07, "6E9088", 0.34), (0.70, 0.105, "4F7568", 0.08)):
            line = self.edge([lift, lift - 0.02, lift + 0.01, lift - 0.015, lift - 0.04], 0.006)
            for _ in range(46):
                x = self.rng.uniform(0, 1)
                if 0.34 < x < 0.60 and self.rng.uniform() < 0.6:
                    continue
                self.pine(x, line[int(x * (W - 1))] + 0.02, tall * self.rng.uniform(0.6, 1.2), color, haze)
            self.land(line, color, "7D9A7B", 0.1, haze)
        near = self.edge([0.77, 0.745, 0.765, 0.76, 0.73], 0.005)
        self.land(near, "9FB381", "618668", 0.25)
        self.dabs(near, 110, ["F4EBDD", "D9A6B4", "B3A6D2", "EFD08C"])

    def pine(self, x, foot, tall, color, haze):
        wide = tall * H * 0.24
        at = self.part(x * W - wide, (foot - tall) * H, x * W + wide, (foot + 0.06 * tall) * H)
        dy = (foot - self.v[at]) / tall
        half = np.clip(1 - dy, 0, 1) * 0.20 * (0.72 + 0.28 * np.abs(np.sin(dy * 12)))
        dx = np.abs(self.x[at] - x * W) / (tall * H)
        mask = np.clip((half - dx) * 30, 0, 1) * (dy > -0.05)
        tone = self.land_color(color) * self.rng.uniform(0.84, 1.08)
        self.lay(mask, tone * (1 - haze) + rgb(self.look["haze"]) * haze, 1.2, 0.8, at)

    def city(self):
        dark = self.phase in ("evening", "night")
        for row, (low, high, wide, color, haze) in enumerate(
            ((0.40, 0.52, 0.05, "8C9DB6", 0.60), (0.46, 0.59, 0.065, "7B8DAA", 0.34), (0.54, 0.64, 0.085, "8E8B9E", 0.14))
        ):
            x = -0.03
            while x < 1:
                w = wide * self.rng.uniform(0.7, 1.35)
                top = self.rng.uniform(low, high)
                # Lower in the middle, where the companion's sky is.
                top += 0.05 * np.exp(-(((x - 0.45) / 0.2) ** 2))
                left, right = x * W, (x + w) * W
                at = self.part(left, top * H, right, H)
                mask = np.clip((self.x[at] - left) / 3, 0, 1) * np.clip((right - self.x[at]) / 3, 0, 1)
                mask *= np.clip((self.y[at] - top * H) / 3, 0, 1)
                tone = self.land_color(color) * self.rng.uniform(0.88, 1.12)
                if row == 2 and self.rng.uniform() < 0.5:
                    tone = self.land_color(["C49A86", "B9A38C", "9A8FA8"][self.rng.integers(3)])
                fade = np.clip(haze + (self.v[at] - top) * 0.7, 0, 0.85)[..., None]
                wall = tone * (1 - fade) + rgb(self.look["haze"]) * fade
                across = np.clip((self.x[at] - left) / (right - left), 0, 1)[..., None]
                self.lay(mask, wall * (1.07 - 0.16 * across), np.pi / 2, 0.5, at)
                size = 0.0085 + 0.0035 * row
                columns = max(2, int(w * W / (size * H * 3.2)))
                for column in range(columns):
                    for floor in np.arange(top + 0.03, 0.72, size * 3.2):
                        lit = self.rng.uniform()
                        if lit < (0.42 if dark else 0.55):
                            continue
                        cx = left + (right - left) * (column + 0.5) / columns
                        if cx < 20 or cx > W - 20:
                            continue
                        glow = rgb("F8CF8E") if dark else rgb(self.look["sky"][1]) * 0.85
                        strength = (0.9 if dark else 0.45) * (1 - haze)
                        y0, x0, s = int(floor * H), int(cx), int(size * H * 0.55)
                        window = self.base[y0 - s : y0 + s + 1, max(0, x0 - s) : x0 + s]
                        window[:] = window * (1 - strength) + glow * strength
                        self.fine[y0 - s : y0 + s, max(0, x0 - s) : x0 + s] = 1
                x += w * self.rng.uniform(0.92, 1.15)
        line = self.edge([0.67, 0.69, 0.685, 0.68, 0.66], 0.016, 60)
        self.land(line, "6C8F74", "7E9F78", 0.1, 0.12, 0.8, 0.6)
        near = self.edge([0.765, 0.745, 0.765, 0.755, 0.725], 0.005)
        for x, tall in ((0.05, 0.17), (0.115, 0.12), (0.70, 0.12), (0.77, 0.15), (0.90, 0.22), (0.97, 0.18)):
            self.tree(x, near[int(x * (W - 1))] + 0.02, tall)
        self.land(near, "9DB37F", "5F8768", 0.25)
        self.dabs(near, 90, ["F4E3C4", "E9A79B", "F1C87F", "F7EFE0"])

    # --- The brush -------------------------------------------------------

    def brushes(self, length, width):
        """Worn flat brushes: streaks of bristles with ragged ends."""
        made = []
        for _ in range(6):
            n = int(length * 1.5) | 1
            yy, xx = np.mgrid[0:n, 0:n].astype(float) - n // 2
            streaks = nd.gaussian_filter1d(self.rng.normal(size=n), max(0.7, width / 16))
            streaks /= np.abs(streaks).max()
            ends = nd.gaussian_filter1d(self.rng.normal(size=n), max(0.7, width / 12))
            ends /= np.abs(ends).max()
            row = np.arange(n)
            dx = np.abs(xx) / (length / 2) + 0.22 * ends[row][:, None]
            dy = np.abs(yy) / (width / 2)
            body = np.clip((1 - dx) * 4, 0, 1) * np.clip((1 - dy**3) * 2.2, 0, 1)
            body *= 0.74 + 0.26 * streaks[row][:, None]
            turned = [
                np.clip(nd.rotate(body, -np.degrees(a), reshape=False, order=1), 0, 1)
                for a in np.linspace(0, np.pi, 24, endpoint=False)
            ]
            made.append(turned)
        return made

    def stroke_over(self, canvas, length, width, spacing, where, wander, jitter, opacity):
        target = nd.gaussian_filter(self.base, (width * 0.16, width * 0.16, 0))
        made = self.brushes(length, width)
        ys = np.arange(0, H + spacing, spacing)
        xs = np.arange(0, W + spacing, spacing)
        spots = np.array([(y, x) for y in ys for x in xs], float)
        spots += self.rng.uniform(-0.6, 0.6, spots.shape) * spacing
        self.rng.shuffle(spots)
        half = made[0][0].shape[0] // 2
        for y, x in spots:
            cy, cx = int(np.clip(y, 0, H - 1)), int(np.clip(x, 0, W - 1))
            if self.rng.uniform() > where[cy, cx]:
                continue
            a = self.angle[cy, cx] + self.rng.normal() * wander
            stamp = made[self.rng.integers(6)][int(np.round((a % np.pi) / np.pi * 24)) % 24]
            color = target[cy, cx] * (1 + self.rng.normal() * jitter) + self.rng.normal(size=3) * jitter * 0.35
            y0, x0 = int(y) - half, int(x) - half
            t, l = max(0, y0), max(0, x0)
            b, r = min(H, y0 + 2 * half + 1), min(W, x0 + 2 * half + 1)
            if b <= t or r <= l:
                continue
            alpha = stamp[t - y0 : b - y0, l - x0 : r - x0, None] * opacity
            area = canvas[t:b, l:r]
            area += (color - area) * alpha

    def draft(self):
        """The layout without the brush, to look at quickly."""
        self.spots = []
        self.grain_low = self.noise(150, 110)
        self.paint_sky()
        self.rng = np.random.default_rng(KINDS.index(self.kind) * 10 + 3)
        getattr(self, self.kind)()
        return np.clip(self.base, 0, 1)

    def paint(self):
        self.spots = []
        self.grain_low = self.noise(150, 110)
        self.paint_sky()
        self.open_sky = np.ones((H, W))
        everywhere = np.ones((H, W))
        if self.kind != "sky":
            self.rng = np.random.default_rng(KINDS.index(self.kind) * 10 + 3)
            before = self.base.copy()
            getattr(self, self.kind)()
            self.open_sky = (np.abs(self.base - before).sum(2) < 0.01).astype(float)
            # No stroke where only sky is, a little over the edge apart.
            everywhere = (nd.gaussian_filter(1 - self.open_sky, 18) > 0.02) * 1.0
        canvas = nd.gaussian_filter(self.base, (14, 14, 0))
        self.stroke_over(canvas, 150, 46, 26, everywhere, 0.30, 0.030, 0.80)
        gap = np.abs(self.base - canvas).sum(2)
        gap = nd.gaussian_filter(gap, 10)
        self.stroke_over(canvas, 78, 22, 15, everywhere * np.clip(0.22 + gap * 5 + self.fine * 0.4, 0, 1), 0.30, 0.028, 0.80)
        gap = nd.gaussian_filter(np.abs(self.base - canvas).sum(2), 5)
        self.stroke_over(canvas, 36, 10, 7, everywhere * np.clip(gap * 6 + self.fine * 0.35 - 0.10, 0, 1), 0.28, 0.026, 0.85)
        gap = nd.gaussian_filter(np.abs(self.base - canvas).sum(2), 2.5)
        self.stroke_over(canvas, 17, 5, 4, everywhere * np.clip(gap * 6 + self.fine * 0.2 - 0.18, 0, 1), 0.25, 0.02, 0.9)
        # Walls and roofs keep their lines, with the brush still to be felt.
        keep = self.sharp[..., None]
        canvas = canvas * (1 - keep) + nd.gaussian_filter(self.base, (0.7, 0.7, 0)) * keep
        for x, y, r, color in self.spots:
            s = int(r * 1.8) + 2
            t, l = max(0, int(y) - s), max(0, int(x) - s)
            b, e = min(H, int(y) + s), min(W, int(x) + s)
            yy, xx = np.mgrid[t:b, l:e].astype(float)
            d = np.hypot((xx - x) / r, (yy - y) / (r * 0.72)) + self.rng.normal(size=yy.shape) * 0.10
            a = np.clip((1 - d) * 2.4, 0, 1)[..., None] * 0.88
            canvas[t:b, l:e] = canvas[t:b, l:e] * (1 - a) + color * a
        if self.kind == "sky" and self.phase in ("night", "evening"):
            self.stars(canvas)
        canvas = self.tooth(canvas)
        if self.kind == "sky":
            return canvas
        land = np.clip(nd.gaussian_filter(1 - self.open_sky, 2.2) * 1.5 - 0.15, 0, 1)
        return np.dstack([canvas, land])

    def stars(self, canvas):
        rng = np.random.default_rng(4)
        sky = np.clip(self.clear * 1.6 - 0.6, 0, 1) * self.open_sky
        count, part = (95, 0.95) if self.phase == "night" else (34, 0.6)
        for _ in range(count):
            x, y = rng.uniform(0, W), rng.uniform(0, H * 0.50)
            r = rng.choice([1.6, 2.1, 2.8, 4.2], p=[0.45, 0.3, 0.18, 0.07])
            s = 12
            t, l = max(0, int(y) - s), max(0, int(x) - s)
            b, e = min(H, int(y) + s), min(W, int(x) + s)
            yy, xx = np.mgrid[t:b, l:e].astype(float)
            d = np.hypot(xx - x, yy - y) / r
            a = (np.clip(1.25 - d, 0, 1) + 0.16 * np.exp(-d * 0.55)) * part * sky[t:b, l:e]
            a = np.clip(a, 0, 1)[..., None]
            canvas[t:b, l:e] = canvas[t:b, l:e] * (1 - a) + rgb("FCE0C2") * a

    def tooth(self, canvas):
        """The grain of the paper the pigment catches on."""
        rng = np.random.default_rng(9)
        grain = nd.gaussian_filter(rng.normal(size=(H, W)), 0.8)
        grain /= grain.std()
        weave = nd.gaussian_filter(rng.normal(size=(H, W)), 2.2)
        weave /= weave.std()
        canvas = canvas * (1 + 0.018 * grain + 0.012 * weave)[..., None]
        return np.clip(canvas, 0, 1)


def light(phase, size=420):
    """The sun or the moon: a soft disc of pastel in a wide glow."""
    rng = np.random.default_rng(12)
    core, rim = (rgb(c) for c in SKY[phase]["light"])
    yy, xx = (np.mgrid[0:size, 0:size] - size / 2) / (size / 2)
    def soft(s):
        n = nd.gaussian_filter(rng.normal(size=(size, size)), s)
        return n / n.std()
    r = np.hypot(xx, yy) + 0.010 * soft(14) + 0.006 * soft(4)
    disc = np.clip((0.46 - r) / 0.055, 0, 1)
    glow = np.exp(-((np.clip(r - 0.40, 0, 1) / 0.21) ** 2)) * 0.50
    glow *= np.clip((1 - np.hypot(xx, yy)) * 5, 0, 1)
    alpha = np.clip(disc * 0.97 + glow * (1 - disc), 0, 1)
    shade = np.clip(0.42 + (xx * 0.7 + yy * 0.8) * 0.75 + 0.14 * soft(16) + 0.05 * soft(5), 0, 1)
    color = core + (rim - core) * shade[..., None]
    if phase == "night":
        # The grey seas of the moon.
        seas = np.clip(soft(24) * 0.5 - 0.15, 0, 1) * disc
        color = color * (1 - 0.20 * seas[..., None]) + rgb("B98F86") * 0.20 * seas[..., None]
    color = np.clip(color * (1 + 0.03 * soft(0.9))[..., None], 0, 1)
    return Image.fromarray((np.dstack([color, alpha]) * 255).astype(np.uint8), "RGBA")


def work(job):
    name, out = job
    kind, phase = name.split("-")
    picture = light(phase) if kind == "light" else Image.fromarray(
        (Scene(kind, phase).paint() * 255).astype(np.uint8)
    )
    picture.save(Path(out) / f"{kind}_{phase}.webp", quality=82, method=6)
    return name


if __name__ == "__main__":
    args = sys.argv[1:]
    out = "assets/scenes"
    if "--out" in args:
        at = args.index("--out")
        out = args[at + 1]
        del args[at : at + 2]
    Path(out).mkdir(parents=True, exist_ok=True)
    names = args or [f"{k}-{p}" for k in ["sky", *KINDS, "light"] for p in PHASES]
    with ProcessPoolExecutor(6) as pool:
        for done in pool.map(work, [(name, out) for name in names]):
            print(done, flush=True)
