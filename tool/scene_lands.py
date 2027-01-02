"""The lands of `paint_scenes.py` that are more than hills: places people in
other parts of the world know, and a place of its own for every companion.

Each method paints one land. Heights are parts of the picture's height, and
the near ground, where the companion and its flowers stand, always begins at
about three quarters of it.
"""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

W, H = 1440, 900

PLACES = ["lavender", "canal", "lighthouse", "canyon", "autumn", "fuji", "torii", "hanok", "jeju"]
HOMES = [
    "pebble", "cat", "bunny", "bear", "chick", "puppy",
    "fox", "penguin", "axolotl", "cloud", "ghost", "drop",
]


def rgb(code):
    return np.array([int(code[i : i + 2], 16) for i in (0, 2, 4)], float) / 255


class Lands:
    # --- Tools -----------------------------------------------------------

    @property
    def dark(self):
        return self.phase in ("evening", "night")

    def misty(self, color, haze):
        return color * (1 - haze) + rgb(self.look["haze"]) * haze

    def shape(self, points, color, shade=None, angle=0.0, haze=0.0, crisp=0.7, lit=False):
        """A thing with straight edges, from corners in parts of the width
        and the height. [lit] keeps its colour whatever the hour."""
        pts = np.array(points, float) * (W, H)
        left, top = pts.min(0) - 2
        right, bottom = pts.max(0) + 2
        if right < 0 or left > W or bottom < 0 or top > H:
            return
        at = self.part(left, top, right, bottom)
        y0, x0 = at[0].start, at[1].start
        h, w = at[0].stop - y0, at[1].stop - x0
        h, w = min(h, H - y0), min(w, W - x0)
        sheet = Image.new("L", (w * 4, h * 4))
        ImageDraw.Draw(sheet).polygon([((x - x0) * 4, (y - y0) * 4) for x, y in pts], fill=255)
        mask = np.asarray(sheet.resize((w, h), Image.BOX), float) / 255
        mix = rgb if lit else self.land_color
        tone = mix(color)
        if shade:
            t = np.clip((self.y[at] - top) / max(1, bottom - top), 0, 1)[..., None]
            tone = tone + (mix(shade) - tone) * t
        self.lay(mask, self.misty(tone, haze), angle, 1, at)
        self.sharp[at] = np.maximum(self.sharp[at], mask * crisp)

    def frame(self, x, foot, size):
        """Corners for a thing [size] tall that stands at [x], [foot]."""
        return lambda *points: [(x + a * size * H / W, foot - b * size) for a, b in points]

    def box(self, f, left, low, right, high, color, **more):
        self.shape(f((left, low), (right, low), (right, high), (left, high)), color, **more)

    def disc(self, x, y, rx, ry, color, **more):
        a = np.linspace(0, 2 * np.pi, 28, endpoint=False)
        self.shape(np.column_stack([x + np.cos(a) * rx * H / W, y + np.sin(a) * ry]), color, **more)

    def line(self, points, wide, color, **more):
        """A band [wide] parts of the height wide along [points]."""
        pts = np.array(points, float) * (W, H)
        step = np.gradient(pts, axis=0)
        step /= np.hypot(*step.T)[:, None] + 1e-9
        across = np.column_stack([-step[:, 1], step[:, 0]])
        half = np.broadcast_to(np.asarray(wide, float), len(pts))[:, None] * H / 2
        ring = np.vstack([pts + across * half, (pts - across * half)[::-1]])
        self.shape(ring / (W, H), color, **more)

    def window(self, f, left, low, right, high, day="8FB4C8", **more):
        self.box(f, left, low, right, high, "FFD78C" if self.dark else day, lit=self.dark, crisp=0.9, **more)

    def sea(self, top, deep="4F8CA6", shallow="A5D0C6", depth=0.24, glints=0.75):
        """Water to the front from a level horizon at [top]."""
        horizon = np.full(W, top)
        t = np.clip((self.v - top) / depth + 0.16 * self.noise(420, 26), 0, 1)
        a, b = self.land_color(deep), self.land_color(shallow)
        water = a + (b - a) * t[..., None]
        water = water * 0.80 + rgb(self.look["sky"][2]) * 0.20
        self.lay(self.below(horizon, 2.5), water, self.noise(300, 60, 1) * 0.06, 0.45)
        glint = np.clip(self.noise(110, 9, 2) * 1.8 - 0.75, 0, 1) * np.clip((self.v - top) * 9, 0, 1)
        self.lay(glint * self.below(horizon) * glints, rgb(self.look["light"][0]) * 0.75 + water * 0.25, 0, 0.8)

    def mist(self, y, wide, part=0.6):
        veil = np.exp(-(((self.v - y) / wide) ** 2)) * (part + 0.3 * self.noise(300, 60))
        self.lay(np.clip(veil, 0, 0.8), rgb(self.look["haze"]) * 0.7 + rgb(self.look["cloud"][0]) * 0.3)

    def cypress(self, x, foot, tall, haze=0.0):
        f = self.frame(x, foot, tall)
        self.shape(
            f((-0.03, 0), (-0.10, 0.2), (-0.10, 0.5), (-0.05, 0.85), (0, 1), (0.05, 0.85), (0.10, 0.5), (0.10, 0.2), (0.03, 0)),
            "6F9568", "3F6650", angle=1.5, haze=haze, crisp=0.3,
        )

    def cone(self, x, top, wide, foot, color, shade, snow=0.0, haze=0.3, bend=1.35):
        """A lone mountain with an even slope, and maybe snow on it."""
        d = np.abs(self.u[0] - x) / wide
        line = np.maximum(top + (foot - top) * (1 - np.clip(1 - d, 0, 1) ** bend), top + 0.006)
        line = np.where(d < 1, line, 1.2) + self.edge([0, 0], 0.003, 40)
        self.land(line, color, shade, foot - top, haze, 0.4, 0.4)
        if snow:
            teeth = 0.022 * self.noise(34, 400, 2)[int(top * H)]
            cap = self.below(line) * np.clip((top + snow + teeth[None, :] - self.v) * 60, 0, 1)
            white = self.land_color("F8F4EE") * 0.95 + 0.04
            side = np.clip((self.u - x) * 9, 0, 1)[..., None] * 0.5
            self.lay(cap, self.misty(white * (1 - side) + self.land_color("A9BAD6") * side, haze * 0.4), 1.0, 0.7)

    def meadow(self, colors, top="9FB381", bottom="618668", count=110, line=(0.77, 0.745, 0.765, 0.76, 0.735)):
        near = self.edge(list(line), 0.005)
        self.land(near, top, bottom, 0.25)
        if count:
            self.dabs(near, count, colors)
        return near

    # --- Places in the west ----------------------------------------------

    def lavender(self):
        self.land(self.edge([0.52, 0.47, 0.50, 0.45, 0.50], 0.010), "8D9DBB", "A7B0C0", 0.2, 0.55, 0.5, 0.1)
        self.land(self.edge([0.585, 0.56, 0.59, 0.555, 0.57], 0.007), "93A886", "B3B98C", 0.1, 0.28)
        field = self.edge([0.635, 0.625, 0.63, 0.62, 0.625], 0.002)
        self.land(field, "B5A3D0", "8A6BB4", 0.15, 0.06, 0.4)
        # Rows that meet far away.
        deep = np.clip(self.v - 0.585, 0.004, 1)
        across = (self.u - 0.46) / deep
        stripe = 0.5 + 0.5 * np.cos(across * 15)
        mask = self.below(field) * np.clip((self.v - 0.64) * 16, 0, 1)
        slope = np.arctan2(1, (self.u - 0.46) / deep * W / H)
        self.lay(mask * np.clip(1.5 - stripe * 2.6, 0, 1) * 0.85, self.land_color("7C9468"), slope, 0.8)
        self.lay(mask * np.clip(stripe * 2.2 - 1.2, 0, 1) * 0.8, self.land_color("B08FDC"), slope, 0.8)
        # A stone farm with its cypresses.
        f = self.frame(0.335, 0.645, 0.10)
        self.box(f, -0.85, 0, 0.85, 0.62, "E7D2AE", shade="CDB08A")
        self.shape(f((-0.95, 0.60), (-0.72, 0.92), (0.72, 0.92), (0.95, 0.60)), "D08A68", "B56E54")
        self.box(f, 0.85, 0, 1.45, 0.42, "DDC6A0")
        self.shape(f((0.80, 0.40), (0.95, 0.62), (1.40, 0.62), (1.55, 0.40)), "C67F60")
        for a in (-0.60, -0.12, 0.38):
            self.window(f, a, 0.24, a + 0.20, 0.46)
        for x, tall in ((0.245, 0.15), (0.268, 0.19), (0.432, 0.17), (0.79, 0.12), (0.81, 0.15), (0.83, 0.11)):
            self.cypress(x, 0.655, tall, 0.06)
        near = self.meadow([], count=0, line=(0.80, 0.785, 0.80, 0.79, 0.775), top="A9BA83")
        self.dabs(near, 260, ["B08FDC", "9A76CE", "C9AEEA", "F4EBDD"], 0.005, 0.20, 0.0075)

    def canal(self):
        self.land(self.edge([0.60, 0.58, 0.59, 0.575, 0.60], 0.02, 50), "8FA792", "A7B79A", 0.1, 0.35)
        paints = ["C9765F", "E3B56B", "7FA3B5", "D9C7A8", "9C6B62", "8FAE8B", "D98E73", "6E87A8", "E8D9B8", "B9705E"]
        x, index = -0.01, 0
        while x < 1.0:
            wide = self.rng.uniform(0.060, 0.082)
            tall = self.rng.uniform(0.20, 0.27) + 0.03 * np.cos((x - 0.45) * 5)
            f = self.frame(x, 0.685, 1)
            w = wide * W / H
            paint = paints[index % len(paints)]
            self.box(f, 0, 0, w * 0.985, tall, paint, angle=1.5)
            # Stepped, bell-shaped and pointed gables in turn.
            m = w / 2
            if index % 3 == 0:
                for s in range(4):
                    self.box(f, m * s * 0.24, tall - 0.002, w - m * s * 0.24, tall + 0.017 * (s + 1), paint)
            elif index % 3 == 1:
                a = np.linspace(-1, 1, 17)
                self.shape(f((0, tall), *[(m + m * t, tall + 0.075 * np.exp(-(t * 2.1) ** 2)) for t in a], (w, tall)), paint)
            else:
                self.shape(f((-0.004, tall), (m, tall + 0.075), (w + 0.004, tall)), "8A5A50")
            self.box(f, 0, tall - 0.006, w * 0.985, tall + 0.003, "F4EBDD")
            for floor in np.arange(0.065, tall - 0.03, 0.052):
                for column in range(3):
                    left = w * (0.13 + column * 0.28)
                    self.box(f, left - 0.004, floor - 0.004, left + w * 0.18 + 0.004, floor + 0.036, "F7F0E4")
                    lights = self.dark and self.rng.uniform() < 0.68
                    self.box(f, left, floor, left + w * 0.18, floor + 0.032, "FFD78C" if lights else "5E7C92", lit=lights, crisp=0.9)
            self.box(f, m - 0.014, 0, m + 0.014, 0.045, "4F6B5C")
            x += wide
            index += 1
        # The quay and the water with the houses in it.
        self.land(np.full(W, 0.683), "C7B8A2", "A8988A", 0.02)
        top = int(0.702 * H)
        mirror = nd.gaussian_filter(self.base[2 * top - H : top][::-1], (9, 2, 0))
        t = np.zeros((H, W, 3))
        t[top : top + len(mirror)] = mirror
        water = t * 0.55 + self.land_color("5F93A8") * 0.30 + rgb(self.look["sky"][1]) * 0.15
        self.lay(self.below(np.full(W, 0.702), 2), water, 0, 0.5)
        glint = np.clip(self.noise(90, 8, 2) * 1.8 - 0.8, 0, 1) * self.below(np.full(W, 0.705))
        self.lay(glint * 0.55, rgb(self.look["light"][0]), 0, 0.8)
        for bx, paint in ((0.36, "C9765F"), (0.73, "4F7F8F")):
            f = self.frame(bx, 0.745, 0.035)
            self.shape(f((-2.1, 0.9), (-1.7, 0), (1.7, 0), (2.2, 1.0), (1.9, 0.85), (-1.9, 0.75)), paint, "6F4A44")
            self.box(f, -0.9, 0.8, 0.8, 1.5, "F4EBDD")
            for a in (-0.7, -0.1, 0.45):
                self.window(f, a, 0.98, a + 0.3, 1.3)
        self.tree(0.03, 0.70, 0.15)
        self.tree(0.965, 0.70, 0.17)
        self.meadow(["E58F9B", "F1C87F", "F7EFE0", "D9738A"], line=(0.79, 0.775, 0.79, 0.78, 0.77), count=150)

    def lighthouse(self):
        self.land(self.edge([0.53, 0.545, 0.57, 0.58, 0.58], 0.004), "8AA3AE", "A3B8B4", 0.05, 0.5)
        self.sea(0.56)
        head = self.edge([1.1, 1.0, 0.80, 0.655, 0.615, 0.60, 0.60, 0.59], 0.010, 60)
        self.land(head + 0.018, "9A8C86", "6F6A74", 0.16, 0.06, 1.2, 0.9)
        self.land(head, "A9BC7E", "84A070", 0.02, 0.04)
        rocks = self.below(head + 0.035, 8) * np.clip(self.noise(60, 50) * 2, 0, 1)
        self.lay(rocks * 0.5, self.land_color("5A5866"), 1.1, 0.8)
        # The tower, white with red bands, and the keeper's house.
        f = self.frame(0.735, 0.622, 0.30)
        for s in range(5):
            a, b = s / 5, (s + 1) / 5
            wa, wb = 0.115 - 0.040 * a, 0.115 - 0.040 * b
            self.shape(
                f((-wa, a * 0.76), (wa, a * 0.76), (wb, b * 0.76), (-wb, b * 0.76)),
                "D9604F" if s % 2 else "FBF6EC", "B94C44" if s % 2 else "DAD5DA", angle=1.5,
            )
        self.box(f, -0.11, 0.755, 0.11, 0.785, "4A4F60")
        self.window(f, -0.055, 0.785, 0.055, 0.885, "FFF0B8")
        self.shape(f((-0.085, 0.88), (0, 0.985), (0.085, 0.88)), "C9503F")
        self.window(f, -0.02, 0.30, 0.02, 0.37)
        g = self.frame(0.835, 0.622, 0.085)
        self.box(g, -0.8, 0, 0.8, 0.55, "FBF6EC", shade="DAD5DA")
        self.shape(g((-0.95, 0.52), (-0.6, 1.0), (0.6, 1.0), (0.95, 0.52)), "C9604F", "A84C48")
        for a in (-0.55, 0.28):
            self.window(g, a, 0.18, a + 0.25, 0.42)
        # A sail far out.
        s = self.frame(0.27, 0.585, 0.055)
        self.shape(s((0.03, 0.15), (0.03, 1), (0.50, 0.18)), "FFFFFF", haze=0.1)
        self.shape(s((-0.03, 0.18), (-0.03, 0.85), (-0.33, 0.2)), "F0E6E0", haze=0.1)
        self.shape(s((-0.42, 0.12), (-0.28, 0), (0.33, 0), (0.50, 0.12)), "A8584C")
        near = self.edge([0.765, 0.78, 0.775, 0.76, 0.735], 0.006)
        for back, part in ((0.030, 0.6), (0.010, 0.9)):
            foam = self.below(near - back, 4) * (1 - self.below(near - back + 0.013, 7))
            foam *= np.clip(0.7 + self.noise(120, 90) * 0.7, 0, 1)
            self.lay(foam * part, rgb(self.look["cloud"][0]), 0, 0.7)
        self.land(near, "A9BC7E", "5F8567", 0.25)
        self.dabs(near, 150, ["E58FB0", "B48FD0", "F7EFE0", "F1C87F"])

    def canyon(self):
        def butte(x, top, wide, foot, haze):
            d = (self.u[0] - x) / wide
            line = np.where(np.abs(d) < 0.55, top, top + (foot - top) * np.clip((np.abs(d) - 0.55) / 0.45, 0, 1) ** 0.62)
            line = np.where(np.abs(d) < 1, line, 1.2) + self.edge([0, 0], 0.005, 30)
            self.land(line, "D98A62", "B5644E", foot - top, haze, 0.4, 0.5)
            mask = self.below(line)
            strata = np.clip(np.sin((self.v + 0.004 * self.noise(200, 40)) * 210) * 1.5, 0, 1)
            self.lay(mask * strata * 0.35 * (1 - haze), self.land_color("F0B88A"), 0, 0.6)
            side = np.clip((self.u - x) / wide * 5 - 0.5, 0, 1)
            self.lay(mask * side * 0.5, self.misty(self.land_color("8A4F58"), haze), 1.5)

        butte(0.06, 0.46, 0.17, 0.64, 0.50)
        butte(0.56, 0.49, 0.13, 0.64, 0.56)
        butte(0.93, 0.43, 0.20, 0.64, 0.46)
        self.land(self.edge([0.625, 0.62, 0.63, 0.625, 0.62], 0.004), "D9A27C", "D4936C", 0.1, 0.35)
        butte(0.27, 0.37, 0.13, 0.67, 0.14)
        butte(0.425, 0.43, 0.055, 0.67, 0.16)
        butte(0.79, 0.39, 0.115, 0.68, 0.10)
        self.land(self.edge([0.665, 0.66, 0.67, 0.66, 0.665], 0.004), "D99A6C", "C98258", 0.12, 0.08, 0.9)
        for _ in range(60):
            x, y = self.rng.uniform(0, 1), self.rng.uniform(0.675, 0.76)
            self.disc(x, y, 0.010 * (y - 0.5) * 5, 0.006 * (y - 0.5) * 5, "8FA070", crisp=0.2)

        def cactus(x, foot, tall):
            f = self.frame(x, foot, tall)
            for pts in (
                [(0, 0), (0, 0.5), (0, 0.95)],
                [(0, 0.38), (-0.20, 0.40), (-0.24, 0.52), (-0.24, 0.74)],
                [(0, 0.28), (0.20, 0.31), (0.24, 0.43), (0.24, 0.60)],
            ):
                self.line(f(*pts), tall * 0.13, "5F8F68", angle=1.5)
                px, py = f(pts[-1])[0]
                self.disc(px, py, tall * 0.065, tall * 0.06, "5F8F68")
            self.line(f((-0.03, 0.03), (-0.03, 0.9)), tall * 0.03, "9CC08A", angle=1.5)

        cactus(0.34, 0.735, 0.13)
        cactus(0.71, 0.715, 0.09)
        near = self.edge([0.77, 0.755, 0.77, 0.76, 0.745], 0.006)
        cactus(0.935, 0.80, 0.30)
        self.land(near, "E3AE7C", "B97A58", 0.25)
        self.dabs(near, 90, ["F4D58A", "E58F7B", "9FB078", "F7EFE0"])

    def autumn(self):
        self.land(self.edge([0.50, 0.45, 0.51, 0.44, 0.49], 0.012), "A596AE", "BBA2A0", 0.2, 0.55)
        for lift, colors, haze, size in (
            (0.585, ["C97A52", "D99A58", "B5604C", "C98B60"], 0.34, 0.055),
            (0.645, ["D9733F", "E5A24A", "B94C3C", "D98640", "8C9A5C"], 0.10, 0.075),
        ):
            line = self.edge([lift, lift - 0.03, lift + 0.01, lift - 0.02, lift - 0.03], 0.006)
            self.land(line, "B98A5C", "A9905F", 0.1, haze)
            for _ in range(85):
                x = self.rng.uniform(0, 1)
                y = line[int(x * (W - 1))] + self.rng.uniform(-0.012, 0.035)
                color = self.land_color(colors[self.rng.integers(len(colors))])
                at, mask, dx, dy = self.blob(x, y, size * 0.5, size * 0.62, 0.3, 0.2)
                lit = np.clip(0.95 - dy * 0.22, 0.65, 1.2)[..., None]
                self.lay(mask, self.misty(color * lit, haze), dx * 0.8, 0.6, at)
        field = self.edge([0.685, 0.68, 0.69, 0.68, 0.675], 0.004)
        self.land(field, "C9BE7C", "9DAA68", 0.1, 0.04)
        # The white church and the red barn.
        f = self.frame(0.40, 0.70, 0.20)
        self.box(f, -0.10, 0, 0.42, 0.30, "FBF6EC", shade="DAD5DA")
        self.shape(f((-0.14, 0.29), (0.02, 0.46), (0.30, 0.46), (0.47, 0.29)), "7B7F92")
        self.box(f, -0.17, 0, 0.0, 0.56, "FFFAF0", shade="E0DADC")
        self.shape(f((-0.19, 0.55), (-0.085, 0.98), (0.02, 0.55)), "7B7F92", angle=1.5)
        self.window(f, -0.115, 0.34, -0.055, 0.46)
        self.box(f, -0.12, 0, -0.05, 0.14, "9A5A4C")
        for a in (0.07, 0.19, 0.31):
            self.window(f, a, 0.10, a + 0.055, 0.23)
        g = self.frame(0.745, 0.715, 0.135)
        self.box(g, -0.62, 0, 0.62, 0.50, "C4493C", shade="9F3A36", angle=1.5)
        self.shape(g((-0.62, 0.48), (-0.45, 0.80), (0, 1.0), (0.45, 0.80), (0.62, 0.48)), "C4493C")
        self.line(g((-0.68, 0.44), (-0.47, 0.80), (0, 1.02), (0.47, 0.80), (0.68, 0.44)), 0.011, "6B5F6C")
        self.box(g, -0.22, 0, 0.22, 0.40, "FBF0E4")
        self.box(g, -0.18, 0.03, 0.18, 0.36, "A83E36")
        self.window(g, -0.10, 0.60, 0.10, 0.76, "F7EFE0")
        self.tree(0.875, 0.755, 0.30, "B9482F", "F0A040")
        self.tree(0.055, 0.745, 0.24, "C4662F", "F2BE54")
        near = self.edge([0.77, 0.755, 0.77, 0.76, 0.745], 0.005)
        self.land(near, "BDB672", "81935C", 0.25)
        self.dabs(near, 190, ["D9602F", "E8A03C", "C0402F", "F0C458", "F4E3C4"], 0.01, 0.22, 0.0075)

    # --- Japan and Korea -------------------------------------------------

    def sakura(self, x, foot, tall, count=34):
        """A wide cherry tree in full bloom."""
        f = self.frame(x, foot, tall)
        self.line(f((0, 0), (0.02, 0.25), (-0.03, 0.5)), [tall * 0.09, tall * 0.065, tall * 0.04], "6B4F4C", angle=1.5)
        for a, b in ((-0.33, 0.66), (0.34, 0.62), (0.10, 0.75)):
            self.line(f((0.0, 0.30), (a * 0.5, 0.48), (a, b)), [tall * 0.05, tall * 0.035, tall * 0.02], "6B4F4C", angle=1.0)
        dark, bright = self.land_color("E38FAA"), self.land_color("FFDCE6")
        for _ in range(count):
            a, d = self.rng.uniform(0, 6.3), self.rng.uniform(0, 1) ** 0.6
            px = x + np.cos(a) * d * tall * 0.46 * H / W
            py = foot - tall * 0.68 + np.sin(a) * d * tall * 0.24
            at, mask, dx, dy = self.blob(px, py, tall * 0.14, tall * 0.11, 0.35, 0.25)
            up = np.clip((foot - tall * 0.50 - self.v[at]) / (tall * 0.42), 0, 1)
            lit = np.clip(up * 0.8 + 0.25 - dy * 0.22, 0, 1)
            self.lay(mask, dark + (bright - dark) * lit[..., None], dx * 0.8, 0.9, at)

    def eaves(self, f, y, half, high, color, shade, lift=0.35, ridge=0.55, edge=None):
        """A tiled roof whose corners turn up."""
        t = np.linspace(-1, 1, 21)
        low = [(half * a, y + high * lift * np.abs(a) ** 3) for a in t]
        top = [(half * ridge * a, y + high * (1 + 0.10 * a * a)) for a in t[::-1]]
        side = lambda s: [
            (s * half * (ridge + (1 - ridge) * q), y + high * ((1.1) * (1 - q) ** 1.5 + lift * q**3)) for q in (0.25, 0.5, 0.75)
        ]
        self.shape(f(*low, *side(1)[::-1], *top, *side(-1)), color, shade)
        if edge:
            self.line(f(*low), high * 0.0 + edge[1], edge[0])

    def pagoda(self, x, foot, tall):
        f = self.frame(x, foot, tall)
        for s in range(5):
            y, half = s * 0.155, 0.155 - s * 0.016
            self.box(f, -half * 0.72, y, half * 0.72, y + 0.10, "D9573F", shade="B03F38")
            self.box(f, -half * 0.72, y + 0.030, half * 0.72, y + 0.040, "F4E6CF")
            for a in (-0.45, -0.07, 0.31):
                self.window(f, half * a, y + 0.045, half * (a + 0.16), y + 0.088, "F4E6CF")
            self.eaves(f, y + 0.092, half * 1.65, 0.066, "5E7480", "46586A", 0.5, 0.45)
        self.line(f((0, 0.84), (0, 1.0)), tall * 0.014, "C9A25C", angle=1.5)
        for y in (0.88, 0.91, 0.94):
            self.line(f((-0.018, y), (0, y), (0.018, y)), tall * 0.010, "C9A25C")

    def fuji(self):
        self.cone(0.455, 0.245, 0.52, 0.60, "7C93BE", "A6B6D0", 0.115, 0.20, 1.75)
        self.mist(0.565, 0.040, 0.55)
        self.land(self.edge([0.575, 0.585, 0.60, 0.595, 0.58, 0.565], 0.008), "7F9C92", "9DB49A", 0.06, 0.34)
        self.sea(0.612, "6F9FC0", "BFDCE4", 0.14, 0.55)
        # The mountain once more, upside down in the lake.
        d = np.abs(self.u - 0.455) / 0.40
        image = np.clip((1 - d) * 0.15 - (self.v - 0.612), 0, 0.02) * 50 * self.below(np.full(W, 0.615))
        self.lay(image * 0.30, self.land_color("8298C2"), 0, 0.5)
        bank = self.edge([0.70, 0.715, 0.745, 0.75, 0.715, 0.685], 0.006)
        self.land(bank, "93AE7C", "7B9C70", 0.1, 0.05)
        self.pagoda(0.785, 0.715, 0.34)
        for x, y, tall in ((0.685, 0.745, 0.15), (0.90, 0.74, 0.24), (0.03, 0.735, 0.26), (0.145, 0.745, 0.17)):
            self.sakura(x, y, tall)
        near = self.edge([0.77, 0.755, 0.77, 0.765, 0.745], 0.005)
        self.land(near, "A3B981", "648A68", 0.25)
        self.dabs(near, 190, ["FFD3DF", "F3A9BF", "FFF0F2", "F7EFE0"], 0.01, 0.22, 0.0065)

    def torii_gate(self, x, foot, tall, haze=0.0):
        f = self.frame(x, foot, tall)
        for s in (-1, 1):
            self.shape(f((s * 0.42, 0), (s * 0.34, 0), (s * 0.31, 0.90), (s * 0.375, 0.90)), "E2573A", "B93A30", angle=1.5, haze=haze)
            self.box(f, s * 0.38 - 0.06, 0, s * 0.38 + 0.06, 0.07, "3F4150", haze=haze)
        self.box(f, -0.50, 0.66, 0.50, 0.725, "DD5238", haze=haze)
        self.box(f, -0.035, 0.72, 0.035, 0.87, "3F4150", haze=haze)
        t = np.linspace(-1, 1, 15)
        for low, high, color, reach in ((0.87, 0.94, "E2573A", 0.58), (0.935, 1.0, "3F4150", 0.63)):
            self.shape(
                f(*[(reach * a, low + 0.055 * a * a) for a in t], *[(reach * a * 1.02, high + 0.065 * a * a) for a in t[::-1]]),
                color, haze=haze,
            )

    def torii(self):
        self.land(self.edge([0.46, 0.40, 0.47, 0.42, 0.45], 0.012), "93A3B4", "AFBBB6", 0.2, 0.60)
        self.land(self.edge([0.54, 0.50, 0.55, 0.52, 0.50], 0.012, 60), "7F9C8C", "9CB092", 0.15, 0.36)
        line = self.edge([0.60, 0.62, 0.655, 0.655, 0.62, 0.595], 0.006)
        for _ in range(60):
            x = self.rng.uniform(0, 1)
            if 0.37 < x < 0.57:
                continue
            self.pine(x, line[int(x * (W - 1))] + 0.02, self.rng.uniform(0.08, 0.15), "4F7565", 0.12)
        self.land(line, "7B9C74", "8FAC78", 0.12, 0.06)
        # A stair up through the gates, smaller and smaller.
        self.shape([(0.452, 0.60), (0.488, 0.60), (0.56, 0.80), (0.38, 0.80)], "D9CDB8", "BDB0A4")
        for i in range(13):
            k = (i / 12) ** 1.5
            y, half = 0.605 + 0.19 * k, 0.020 + 0.068 * k
            self.line([(0.47 - half, y), (0.47, y), (0.47 + half, y)], 0.0022 + 0.003 * k, "948A86")
        for foot, tall, haze in ((0.618, 0.10, 0.25), (0.642, 0.145, 0.15), (0.685, 0.21, 0.05), (0.755, 0.34, 0.0)):
            self.torii_gate(0.47, foot, tall, haze)
        for x in (0.335, 0.605):
            g = self.frame(x, 0.775, 0.115)
            self.box(g, -0.20, 0, 0.20, 0.10, "A39C9C")
            self.box(g, -0.08, 0.1, 0.08, 0.50, "B9B2AE", shade="948D92")
            self.box(g, -0.19, 0.48, 0.19, 0.56, "A39C9C")
            self.window(g, -0.13, 0.56, 0.13, 0.76, "F4E6CF")
            self.shape(g((-0.28, 0.75), (-0.10, 0.93), (0.10, 0.93), (0.28, 0.75)), "8A8590")
        for x, y, tall, leaf, light in (
            (0.10, 0.765, 0.34, "B93A30", "F0804A"), (0.225, 0.745, 0.20, "C9562F", "F4A850"),
            (0.895, 0.765, 0.36, "C2402F", "F28C4C"), (0.745, 0.745, 0.21, "B5352F", "E8704A"),
        ):
            self.tree(x, y, tall, leaf, light)
        near = self.edge([0.775, 0.765, 0.785, 0.77, 0.755], 0.005)
        self.land(near, "9DB27A", "5F8463", 0.25)
        self.dabs(near, 170, ["D9482F", "F0904A", "C0352F", "F7C46C"], 0.008, 0.22, 0.007)

    def hanok(self):
        for lift, haze, color in ((0.40, 0.62, "8B9BB8"), (0.47, 0.40, "7C93A4")):
            self.land(self.edge([lift + 0.05, lift, lift + 0.07, lift - 0.03, lift + 0.05, lift + 0.01], 0.018, 50), color, "A3B5B0", 0.2, haze)
        self.mist(0.57, 0.035, 0.5)
        self.land(self.edge([0.585, 0.60, 0.61, 0.60, 0.58], 0.014, 50), "7B9C80", "98B088", 0.1, 0.18)

        def house(x, foot, size, haze=0.0):
            f = self.frame(x, foot, size)
            self.box(f, -0.98, 0, 0.98, 0.12, "BDB2A6", haze=haze)
            self.box(f, -0.86, 0.12, 0.86, 0.50, "F6EBD6", shade="DFCBB0", haze=haze)
            for a in np.linspace(-0.86, 0.86, 6):
                self.box(f, a - 0.025, 0.12, a + 0.025, 0.52, "8A5B46", haze=haze)
            self.box(f, -0.88, 0.45, 0.88, 0.51, "7A4F40", haze=haze)
            for i in range(5):
                left = -0.86 + 0.344 * i + 0.075
                self.window(f, left, 0.17, left + 0.19, 0.41, "FFF8E8", haze=haze)
                self.line(f((left + 0.095, 0.17), (left + 0.095, 0.29), (left + 0.095, 0.41)), size * 0.014, "A87858", haze=haze)
                self.line(f((left, 0.29), (left + 0.095, 0.29), (left + 0.19, 0.29)), size * 0.014, "A87858", haze=haze)
            self.eaves(f, 0.50, 1.28, 0.40, "5F6B80", "3F4A5E", 0.42, 0.62)
            for a in np.linspace(-0.95, 0.95, 20):
                self.line(
                    f((a * 1.14, 0.55 + 0.17 * abs(a) ** 3), (a * 0.93, 0.70), (a * 0.80, 0.88)),
                    size * 0.016, "7C88A0", angle=1.2, crisp=0.5, haze=haze,
                )
            self.line(f(*[(0.80 * a, 0.915 + 0.045 * a * a) for a in np.linspace(-1, 1, 9)]), size * 0.055, "E8E2DC", haze=haze)

        for x, foot, size, haze in (
            (0.30, 0.635, 0.085, 0.24), (0.56, 0.63, 0.08, 0.26), (0.93, 0.64, 0.10, 0.20), (0.05, 0.65, 0.10, 0.18),
            (0.43, 0.67, 0.12, 0.08), (0.18, 0.695, 0.14, 0.04),
        ):
            house(x, foot, size, haze)
        self.tree(0.60, 0.70, 0.13)
        house(0.745, 0.725, 0.205)
        # The low wall of stone and clay with its own little roof.
        wall = self.frame(0, 0.768, 1)
        for left, right in ((-0.02, 0.585), (0.925, 1.66)):
            self.box(wall, left, 0, right, 0.040, "D9BF9C", shade="BFA07E")
            for a in np.arange(left + 0.012, right, 0.030):
                for row in (0.010, 0.026):
                    px, py = wall((a + row * 0.9, row))[0]
                    self.disc(px, py, 0.011, 0.006, "A9988C")
            self.box(wall, left - 0.008, 0.038, right + 0.008, 0.054, "55617A", shade="434E64")
        self.sakura(0.955, 0.775, 0.30)
        self.sakura(0.065, 0.765, 0.22)
        near = self.edge([0.775, 0.765, 0.78, 0.77, 0.76], 0.004)
        self.land(near, "A9B981", "6B8C66", 0.25)
        self.dabs(near, 150, ["E58FA8", "F7D2DC", "F7EFE0", "F1C87F"])

    def jeju(self):
        self.sea(0.565, "3F93AC", "8FD3CC")
        # Seongsan, the crater that rises out of the sea.
        d = (self.u[0] - 0.60) / 0.20
        crown = 0.435 + 0.010 * np.cos(d * 26) + 0.016 * np.abs(d)
        line = np.where(np.abs(d) < 0.62, crown, 0.445 + 0.155 * np.clip((np.abs(d) - 0.62) / 0.38, 0, 1) ** 0.75)
        line = np.where(np.abs(d) < 1, line, 1.2)
        self.land(line, "8CAE78", "71907C", 0.15, 0.20, 0.5, 0.6)
        cliff = self.below(line + 0.035 + 0.01 * np.sin(d * 9)) * np.clip(self.noise(26, 200) * 1.3 + 0.55, 0, 1) * (self.v < 0.60)
        self.lay(cliff * 0.75, self.misty(self.land_color("7C6F74"), 0.18), 1.5, 0.8)
        spit = self.edge([0.66, 0.655, 0.635, 0.60, 0.59, 0.61, 0.64], 0.004)
        self.land(spit, "B9C07A", "9DB070", 0.05, 0.12)
        field = self.edge([0.665, 0.67, 0.68, 0.67, 0.655], 0.004)
        self.land(field, "F4D452", "E8BC3C", 0.10, 0.03, 0.8, 0.8)
        for x in self.rng.uniform(0, 1, 220):
            y = field[int(x * (W - 1))] + self.rng.uniform(0.01, 0.10)
            self.disc(x, y, 0.004 + (y - 0.66) * 0.05, 0.003 + (y - 0.66) * 0.03, ["FBE784", "A9B858", "FFD93C"][self.rng.integers(3)], crisp=0.3)
        # Black basalt walls between the fields.
        for y, size in ((0.690, 0.006), (0.742, 0.010)):
            wall = y + 0.012 * np.sin(self.u[0] * 5 + y * 40)
            x = 0.0
            while x < 1:
                top = wall[min(W - 1, int(x * W))]
                for row in range(2):
                    self.disc(x + row * size * 0.3, top - row * size * 1.2, size * self.rng.uniform(0.9, 1.2), size * 0.8,
                              ["5C5A66", "6E6B76", "4C4B58"][self.rng.integers(3)])
                x += size * 1.15
        # A stone grandfather watches over them.
        f = self.frame(0.325, 0.775, 0.165)
        self.shape(f((-0.20, 0), (0.20, 0), (0.23, 0.35), (0.17, 0.58), (-0.17, 0.58), (-0.23, 0.35)), "8A8790", "65636F")
        px, py = f((0, 0.70))[0]
        self.disc(px, py, 0.033, 0.030, "918E97")
        self.shape(f((-0.27, 0.79), (0.27, 0.79), (0.18, 0.86), (0.15, 0.98), (-0.15, 0.98), (-0.18, 0.86)), "74727E")
        for s in (-1, 1):
            px, py = f((s * 0.075, 0.72))[0]
            self.disc(px, py, 0.008, 0.008, "4A4854")
        self.shape(f((-0.03, 0.71), (0.03, 0.71), (0.045, 0.62), (-0.045, 0.62)), "7B7883")
        self.line(f((-0.19, 0.30), (0, 0.33), (0.15, 0.36)), 0.011, "6B6975")
        self.line(f((0.19, 0.20), (0, 0.19), (-0.12, 0.22)), 0.011, "6B6975")
        self.palm(0.945, 0.80, 0.34, -0.02)
        near = self.edge([0.775, 0.765, 0.785, 0.77, 0.755], 0.005)
        self.land(near, "A3BC74", "5F8C62", 0.25)
        self.dabs(near, 210, ["FFDF4C", "FBE784", "F4C93C", "F7EFE0"], 0.006, 0.20, 0.007)

    # --- A place for each companion --------------------------------------

    def pebble(self):
        """A brook full of round stones."""
        self.land(self.edge([0.53, 0.49, 0.54, 0.48, 0.52], 0.012), "8FA9A6", "A9BDA4", 0.2, 0.55)
        line = self.edge([0.62, 0.60, 0.625, 0.60, 0.59], 0.008)
        self.land(line, "8CAA80", "A3B985", 0.15, 0.20)
        for x, tall in ((0.08, 0.14), (0.16, 0.10), (0.66, 0.10), (0.90, 0.17), (0.80, 0.12)):
            self.tree(x, line[int(x * W)] + 0.02, tall, "6B9470", "A9C27F")
        bank = self.edge([0.665, 0.67, 0.68, 0.67, 0.655], 0.004)
        self.land(bank, "A9BE7F", "84A673", 0.12, 0.05)
        middle = 0.43 + 0.055 * np.sin((self.v - 0.62) * 30)
        half = 0.012 + np.clip(self.v - 0.63, 0, 1) ** 1.2 * 1.6
        brook = np.clip((half - np.abs(self.u - middle)) * 90, 0, 1) * np.clip((self.v - 0.635) * 60, 0, 1)
        water = self.land_color("6FB0C4") * 0.7 + rgb(self.look["sky"][1]) * 0.3
        self.lay(brook, water + 0.06 * self.noise(160, 14)[..., None], 0.1, 0.6)
        glint = np.clip(self.noise(80, 8, 2) * 1.8 - 0.7, 0, 1) * brook
        self.lay(glint * 0.7, rgb(self.look["light"][0]), 0, 0.8)
        greys = ["B9B4BE", "9C9AA8", "D3CBC4", "A7A3A0", "C4B3A8", "8A8C9C"]

        def stone(x, y, r):
            color = greys[self.rng.integers(len(greys))]
            self.disc(x, y + r * 0.25, r * 1.12, r * 0.55, "5B7A78", crisp=0.2)
            self.disc(x, y, r, r * 0.68, color, shade="6F7082")
            self.disc(x - r * 0.25 * H / W, y - r * 0.26, r * 0.45, r * 0.20, "F4EFEA", crisp=0.35)

        for y in np.sort(self.rng.uniform(0.655, 0.77, 46)):
            at = int(y * H)
            side = self.rng.choice([-1, 1])
            x = middle[at, 0] + side * half[at, 0] * self.rng.uniform(0.75, 1.15)
            stone(x, y, 0.006 + (y - 0.64) * self.rng.uniform(0.10, 0.20))
        # A tower of them, as people leave behind.
        y = 0.765
        for r in (0.040, 0.031, 0.024, 0.017, 0.011):
            stone(0.315 + self.rng.uniform(-0.003, 0.003), y, r)
            y -= r * 1.15
        near = self.edge([0.765, 0.765, 0.79, 0.775, 0.745], 0.005)
        self.land(near, "A3B77C", "5F8567", 0.25)
        for x, r in ((0.03, 0.030), (0.075, 0.020), (0.945, 0.034), (0.985, 0.022), (0.50, 0.016)):
            stone(x, near[int(x * (W - 1))] + 0.012, r)
        self.dabs(near, 120, ["F4E3C4", "B7C9F0", "F7EFE0", "F1C87F"])

    def cat(self):
        """Warm roofs to walk over, and a big old one to sit on."""
        self.land(self.edge([0.52, 0.49, 0.53, 0.48, 0.51], 0.010), "93A3BC", "A9B6BC", 0.2, 0.55)
        walls = ["F4DDBE", "EBC6A8", "F7EBD6", "E3B9A0", "DCD3CC"]
        roofs = [("D9805C", "B9604A"), ("C96F55", "A3503F"), ("E0946A", "C0704F"), ("B5655C", "8F4A4A")]
        for foot, low, high, wide, haze, count in (
            (0.64, 0.075, 0.12, 0.085, 0.36, 15), (0.70, 0.10, 0.165, 0.115, 0.16, 11), (0.77, 0.12, 0.20, 0.16, 0.02, 8),
        ):
            for i in range(count):
                x = (i + self.rng.uniform(0.2, 0.8)) / count
                tall = self.rng.uniform(low, high) * (0.62 if 0.38 < x < 0.56 else 1)
                half = wide * self.rng.uniform(0.40, 0.54) * W / H
                f = self.frame(x, foot, 1)
                self.box(f, -half, -0.02, half, tall * 0.62, walls[self.rng.integers(5)], haze=haze)
                a, b = roofs[self.rng.integers(4)]
                chimney = half * self.rng.choice([-0.5, 0.45])
                self.box(f, chimney - 0.011, tall * 0.7, chimney + 0.011, tall * 1.10, "A8695A", haze=haze)
                self.box(f, chimney - 0.015, tall * 1.08, chimney + 0.015, tall * 1.13, "8A5650", haze=haze)
                self.shape(f((-half * 1.10, tall * 0.60), (-half * 0.72, tall), (half * 0.72, tall), (half * 1.10, tall * 0.60)), a, b, haze=haze)
                for row in (0.70, 0.80, 0.90):
                    reach = half * (1.10 - (row - 0.60) * 0.95)
                    self.line(f((-reach, tall * row), (0, tall * row), (reach, tall * row)), 0.0022, "9A5346", haze=haze, crisp=0.4)
                for c in np.linspace(-0.62, 0.62, 3):
                    self.window(f, half * c - 0.010, tall * 0.26, half * c + 0.010, tall * 0.48, haze=haze)
        near = self.edge([0.765, 0.755, 0.775, 0.765, 0.745], 0.004)
        for x, tall in ((0.02, 0.15), (0.975, 0.20)):
            self.tree(x, 0.79, tall)
        self.land(near, "A9BC80", "648A68", 0.25)
        self.dabs(near, 130, ["F2A7A0", "F7EFE0", "F1C87F", "E58F7B"])

    def bunny(self):
        """Soft mounds with round doors, and rows of carrots."""
        self.land(self.edge([0.53, 0.48, 0.54, 0.49, 0.53], 0.008), "93B2A8", "B3C8AC", 0.2, 0.52)
        self.land(self.edge([0.60, 0.575, 0.61, 0.58, 0.575], 0.006), "96B884", "B3C98C", 0.15, 0.22)

        def mound(x, foot, wide, tall, door, haze=0.0):
            d = np.clip(np.abs(self.u[0] - x) / wide, 0, 1)
            line = np.where(d < 1, foot - tall * np.sqrt(1 - d**2.2), 1.2) + self.edge([0, 0], 0.003, 40)
            self.land(line, "A9CB7C", "7FAA6C", tall * 1.1, haze, 0.5)
            r = tall * 0.30
            cy = foot - r * 0.95
            self.disc(x, cy, r * 1.22, r * 1.22, "D9C3A0", haze=haze)
            self.disc(x, cy, r, r, door, haze=haze)
            self.line([(x - r * 0.02, cy - r * 0.9), (x, cy), (x + r * 0.02, cy + r * 0.9)], r * 0.07, "7A5040", haze=haze)
            self.disc(x + r * 0.5 * H / W, cy, r * 0.12, r * 0.12, "F4D58A")
            for s in (-1, 1):
                wx = x + s * r * 2.3 * H / W
                self.disc(wx, cy - r * 0.35, r * 0.46, r * 0.46, "F4E6CF", haze=haze)
                self.disc(wx, cy - r * 0.35, r * 0.33, r * 0.33, "FFD78C" if self.dark else "8FB4C8", lit=self.dark)
            self.line([(x + wide * 0.35, foot - tall * 0.85), (x + wide * 0.35, foot - tall * 1.2)], r * 0.32, "B98A70", haze=haze)

        mound(0.30, 0.655, 0.085, 0.085, "D9776B", 0.16)
        mound(0.56, 0.65, 0.07, 0.07, "7FA3C4", 0.18)
        mound(0.745, 0.715, 0.145, 0.165, "E0A04C")
        field = self.edge([0.685, 0.68, 0.70, 0.715, 0.70], 0.004)
        self.land(field, "B5A06C", "9A7F58", 0.06, 0.05)
        deep = np.clip(self.v - 0.60, 0.01, 1)
        stripe = np.clip(np.cos((self.u - 0.35) / deep * 16) * 2 - 0.4, 0, 1)
        self.lay(self.below(field + 0.006) * stripe * 0.9, self.land_color("7FB05C"), 1.2, 0.9)
        for x, y in zip(self.rng.uniform(0.05, 0.60, 34), np.sort(self.rng.uniform(0.705, 0.765, 34))):
            r = 0.005 + (y - 0.69) * 0.09
            self.disc(x, y, r * 0.8, r * 0.7, "F08C3C")
            for a in (-0.9, 0, 0.9):
                self.line([(x, y - r * 0.4), (x + a * r * 0.5, y - r * 1.4), (x + a * r * 0.9, y - r * 2.4)], r * 0.45, "6FA050", angle=1.4)
        near = self.edge([0.775, 0.765, 0.775, 0.755, 0.735], 0.005)
        self.land(near, "AECB80", "6B9A68", 0.25)
        self.dabs(near, 170, ["FFFFFF", "F7C9D6", "FBE28C", "F7EFE0"])

    def bear(self):
        """A pine wood with honey, and a river to fish in."""
        for lift, haze, color in ((0.43, 0.60, "8296A8"), (0.50, 0.42, "73909A")):
            self.land(self.edge([lift, lift - 0.05, lift + 0.05, lift - 0.02, lift + 0.03], 0.016, 60), color, "9DB2AC", 0.2, haze)
        for lift, tall, color, haze, count in ((0.60, 0.11, "6A9084", 0.34, 70), (0.655, 0.18, "4C7564", 0.14, 52)):
            line = self.edge([lift - 0.02, lift, lift + 0.015, lift, lift - 0.02], 0.005)
            for _ in range(count):
                x = self.rng.uniform(0, 1)
                if 0.36 < x < 0.56 and self.rng.uniform() < 0.8:
                    continue
                self.pine(x, line[int(x * (W - 1))] + 0.02, tall * self.rng.uniform(0.65, 1.2), color, haze)
            self.land(line, "7E9A74", "93AB7A", 0.1, haze)
        middle = 0.45 + 0.05 * np.sin((self.v - 0.60) * 22)
        half = 0.010 + np.clip(self.v - 0.64, 0, 1) * 1.15
        river = np.clip((half - np.abs(self.u - middle)) * 90, 0, 1) * np.clip((self.v - 0.655) * 60, 0, 1)
        self.lay(river, self.land_color("5E9DB0") * 0.75 + rgb(self.look["sky"][1]) * 0.25, 0, 0.5)
        glint = np.clip(self.noise(80, 8, 2) * 1.8 - 0.6, 0, 1) * river
        self.lay(glint * 0.7, rgb(self.look["light"][0]), 0, 0.8)
        # A great old tree with a hive on its branch.
        f = self.frame(0.885, 0.80, 0.52)
        self.shape(f((-0.13, 0), (0.15, 0), (0.085, 0.16), (0.055, 1.1), (-0.045, 1.1), (-0.075, 0.16)), "8A6650", "6B4C40", angle=1.5)
        for a in (-0.03, 0.02, 0.05):
            self.line(f((a, 0.05), (a * 0.7, 0.4), (a * 0.5, 0.85)), 0.004, "553C36", angle=1.5)
        self.line(f((-0.04, 0.60), (-0.22, 0.66), (-0.40, 0.65)), [0.034, 0.024, 0.012], "7A5846")
        px, py = f((-0.30, 0.50))[0]
        for r, dy in ((0.018, -0.042), (0.030, -0.022), (0.036, 0.002), (0.030, 0.026), (0.018, 0.045)):
            self.disc(px, py + dy, r, 0.016, "F0B447", shade="D08F35")
        self.disc(px, py + 0.012, 0.009, 0.010, "5A3A2C")
        for _ in range(46):
            a, d = self.rng.uniform(0, 6.3), self.rng.uniform(0, 1) ** 0.6
            up = -np.sin(a) * d
            at, mask, dx, dy = self.blob(0.89 + np.cos(a) * d * 0.25 * H / W, 0.275 - up * 0.15, 0.085, 0.065, 0.35, 0.25)
            lit = np.clip(0.5 + up * 0.5 - dy * 0.22, 0, 1)[..., None]
            self.lay(mask, self.land_color("55805F") * (1 - lit) + self.land_color("9FBC74") * lit, dx * 0.8, 0.9, at)
        near = self.edge([0.765, 0.765, 0.785, 0.775, 0.755], 0.005)
        self.land(near, "98B078", "587F62", 0.25)
        self.dabs(near, 130, ["F4C95C", "F7EFE0", "D9607B", "F1C87F"])

    def chick(self):
        """Golden fields, a windmill and bales of straw."""
        self.land(self.edge([0.545, 0.52, 0.55, 0.515, 0.54], 0.007), "9DB0A8", "B9C4A8", 0.2, 0.5)
        fields = [("E8CB74", "D9B158"), ("A9C07C", "8CAD70"), ("F0D888", "DDBB62"), ("C9C878", "A9B568")]
        for step in range(4):
            line = self.edge([0.595 + step * 0.032 + d for d in (0.0, -0.012, 0.008, -0.010, 0.004)], 0.003)
            self.land(line, *fields[step], 0.05, 0.28 - step * 0.08, 0.6, 0.5)
        for x, y, tall in ((0.10, 0.615, 0.07), (0.14, 0.62, 0.05), (0.58, 0.61, 0.055), (0.93, 0.62, 0.08)):
            self.tree(x, y, tall)
        f = self.frame(0.755, 0.705, 0.25)
        self.shape(f((-0.19, 0), (0.19, 0), (0.115, 0.62), (-0.115, 0.62)), "FBF1DF", "D9C7B4", angle=1.5)
        self.shape(f((-0.145, 0.61), (-0.08, 0.76), (0.08, 0.76), (0.145, 0.61)), "C96F55", "A8584A")
        self.box(f, -0.05, 0, 0.05, 0.17, "9A6048")
        for y in (0.28, 0.44):
            self.window(f, -0.03, y, 0.03, y + 0.075)
        cx, cy = 0.0, 0.66
        for a in np.radians((28, 118, 208, 298)):
            ux, uy = np.cos(a), np.sin(a)
            self.line(f((cx, cy), (cx + ux * 0.24, cy + uy * 0.24), (cx + ux * 0.48, cy + uy * 0.48)), 0.006, "7A5546")
            px, py = -uy * 0.085, ux * 0.085
            self.shape(
                f((cx + ux * 0.13, cy + uy * 0.13), (cx + ux * 0.47, cy + uy * 0.47), (cx + ux * 0.47 + px, cy + uy * 0.47 + py), (cx + ux * 0.13 + px, cy + uy * 0.13 + py)),
                "FFF6E6", "E8D6C0",
            )
        px, py = f((cx, cy))[0]
        self.disc(px, py, 0.010, 0.010, "7A5546")
        for x, y, r in ((0.30, 0.735, 0.034), (0.385, 0.715, 0.024), (0.235, 0.712, 0.022), (0.585, 0.725, 0.028)):
            self.box(self.frame(x, y + r, 1), -r * 0.2, 0, r * 1.5, r * 1.98, "DDB052", shade="BC8C3C")
            self.disc(x - r * 0.2 * H / W, y, r, r, "F2CF74", shade="D9AC50")
            for k in (0.68, 0.36):
                self.disc(x - r * 0.2 * H / W, y, r * k, r * k, "C99A44" if k > 0.5 else "F2CF74", crisp=0.5)
        near = self.edge([0.77, 0.755, 0.77, 0.76, 0.745], 0.005)
        self.land(near, "B5C67C", "749A64", 0.25)
        self.dabs(near, 170, ["FFD94C", "FFFFFF", "F7E28C", "F08C5C"])

    def puppy(self):
        """A park to run in, with a house of one's own."""
        self.land(self.edge([0.53, 0.51, 0.54, 0.50, 0.52], 0.018, 50), "8FAF9C", "A9C2A0", 0.15, 0.45)
        back = self.edge([0.60, 0.595, 0.61, 0.595, 0.59], 0.004)
        self.land(back, "A5C97C", "8CBA70", 0.15, 0.12, 0.3)
        for x in np.linspace(0.02, 0.98, 13):
            if 0.36 < x < 0.54:
                continue
            self.tree(x + self.rng.uniform(-0.02, 0.02), back[int(x * (W - 1))] + 0.02, self.rng.uniform(0.11, 0.17), "6B9F68", "B3D080")
        # Mown stripes, a path and a pond.
        stripe = np.clip(np.sin((self.u - 0.45) / np.clip(self.v - 0.50, 0.02, 1) * 10) * 3, 0, 1)
        self.lay(self.below(back + 0.02) * stripe * 0.35, self.land_color("C4DE90"), 1.2, 0.3)
        pond = np.clip((1 - np.hypot((self.u - 0.33) / 0.115, (self.v - 0.69) / 0.028)) * 9, 0, 1)
        self.lay(np.clip(pond * 1.6, 0, 1), self.land_color("D9CDB0"))
        inner = np.clip((1 - np.hypot((self.u - 0.33) / 0.107, (self.v - 0.69) / 0.0245)) * 9, 0, 1)
        self.lay(inner, self.land_color("6FB8D0") * 0.7 + rgb(self.look["sky"][1]) * 0.3, 0, 0.6)
        glint = np.clip(self.noise(80, 8, 2) * 1.8 - 0.6, 0, 1) * inner
        self.lay(glint * 0.7, rgb(self.look["light"][0]), 0, 0.8)
        v = np.linspace(0.62, 0.80, 12)
        self.line([(0.52 + 0.03 * np.sin((a - 0.6) * 22), a) for a in v], 0.018 + (v - 0.62) * 0.42, "EBD9B4", crisp=0.2)
        f = self.frame(0.765, 0.745, 0.165)
        self.box(f, -0.40, 0, 0.40, 0.52, "F2C98A", shade="DDA766")
        for y in (0.13, 0.26, 0.39):
            self.line(f((-0.40, y), (0, y), (0.40, y)), 0.0022, "B98650", crisp=0.5)
        self.shape(f((-0.40, 0.50), (0, 0.90), (0.40, 0.50)), "F2C98A")
        self.disc(*f((0, 0.27))[0], 0.030, 0.034, "5A4440")
        self.box(f, -0.182, 0, 0.182, 0.27, "5A4440")
        self.line(f((-0.54, 0.40), (0, 0.97), (0.54, 0.40)), 0.022, "D9574C")
        bone = f((0, 0.62))[0]
        self.line([(bone[0] - 0.014, bone[1]), (bone[0], bone[1]), (bone[0] + 0.014, bone[1])], 0.009, "FFFFFF")
        for s in (-1, 1):
            for q in (-1, 1):
                self.disc(bone[0] + s * 0.015, bone[1] + q * 0.0055, 0.0070, 0.0070, "FFFFFF")
        self.disc(0.655, 0.758, 0.019, 0.019, "F0604C", shade="C0443C")
        self.line([(0.645, 0.752), (0.655, 0.759), (0.667, 0.757)], 0.006, "FFFFFF")
        near = self.edge([0.775, 0.765, 0.775, 0.765, 0.745], 0.005)
        self.land(near, "ABCF7C", "649A64", 0.25)
        self.dabs(near, 130, ["FFFFFF", "FFE06C", "F7C9D6", "9FC4F0"])

    def toadstool(self, x, foot, tall, cap="D9483C"):
        f = self.frame(x, foot, tall)
        self.shape(f((-0.13, 0), (0.13, 0), (0.09, 0.62), (-0.09, 0.62)), "FBF1DF", "DCC9B4", angle=1.5)
        a = np.linspace(0, np.pi, 15)
        self.shape(f(*[(0.46 * np.cos(t), 0.52 + 0.46 * np.sin(t)) for t in a]), cap, "A8342F")
        for dx, dy, r in ((-0.20, 0.68, 0.065), (0.06, 0.82, 0.075), (0.25, 0.64, 0.050), (-0.02, 0.60, 0.045)):
            px, py = f((dx, dy))[0]
            self.disc(px, py, r * tall, r * tall * 0.8, "FFF6EA")

    def fox(self):
        """A birch wood in autumn, with toadstools."""
        self.land(self.edge([0.52, 0.48, 0.53, 0.47, 0.51], 0.014, 60), "B09AAE", "C9AC9C", 0.2, 0.55)
        line = self.edge([0.61, 0.60, 0.625, 0.605, 0.60], 0.006)
        self.land(line, "D0A868", "C0935A", 0.12, 0.22)
        for x in self.rng.uniform(0, 1, 46):
            if 0.38 < x < 0.56:
                continue
            leaf, light = [("C9763F", "F0B45C"), ("B9583C", "E8904C"), ("C99A3F", "F4D06C")][self.rng.integers(3)]
            color, y = self.land_color(leaf if self.rng.uniform() < 0.5 else light), line[int(x * (W - 1))]
            at, mask, dx, dy = self.blob(x, y - self.rng.uniform(0, 0.07), 0.045, 0.055, 0.3, 0.3)
            self.lay(mask, self.misty(color, 0.28), dx * 0.8, 0.5, at)
        floor = self.edge([0.675, 0.67, 0.685, 0.675, 0.665], 0.004)
        self.land(floor, "D99C50", "BE7B42", 0.12, 0.04, 0.9)

        def birch(x, foot, wide, top):
            lean = self.rng.uniform(-0.010, 0.010)
            self.line([(x, foot), (x + lean * 0.5, (foot + top) / 2), (x + lean, top)], [wide, wide * 0.85, wide * 0.6], "F7F1E8", angle=1.5)
            self.line([(x + wide * 0.28 * H / W, foot), (x + lean * 0.5 + wide * 0.25 * H / W, (foot + top) / 2), (x + lean + wide * 0.2 * H / W, top)], wide * 0.3, "C9BDC0", angle=1.5, crisp=0.4)
            for y in np.arange(top + 0.02, foot - 0.01, 0.026):
                side = self.rng.choice([-1, 1])
                px = x + lean * (foot - y) / (foot - top)
                reach = wide * self.rng.uniform(0.15, 0.4) * H / W
                edge = px + side * wide * 0.36 * H / W
                self.line([(edge, y), (edge - side * reach / 2, y + 0.001), (edge - side * reach, y)], 0.0045, "4F4248")

        def crown(x, y, size, leaf, light):
            dark, bright = self.land_color(leaf), self.land_color(light)
            for _ in range(24):
                a, d = self.rng.uniform(0, 6.3), self.rng.uniform(0, 1) ** 0.6
                at, mask, dx, dy = self.blob(x + np.cos(a) * d * size * H / W, y + np.sin(a) * d * size * 0.7, size * 0.42, size * 0.34, 0.35, 0.25)
                lit = np.clip(0.5 - np.sin(a) * d * 0.5 - dy * 0.2, 0, 1)[..., None]
                self.lay(mask, dark + (bright - dark) * lit, dx * 0.8, 0.9, at)

        for x, foot, wide, top, size, tone in (
            (0.30, 0.695, 0.016, 0.42, 0.075, 0), (0.62, 0.69, 0.015, 0.44, 0.07, 1), (0.235, 0.71, 0.020, 0.38, 0.09, 1),
            (0.70, 0.715, 0.021, 0.36, 0.095, 2), (0.80, 0.735, 0.026, 0.30, 0.11, 0), (0.145, 0.735, 0.026, 0.30, 0.11, 2),
            (0.055, 0.775, 0.036, 0.20, 0.14, 0), (0.93, 0.775, 0.038, 0.18, 0.15, 1),
        ):
            birch(x, foot, wide, top)
            crown(x, top, size, *(("C0622F", "F4A94C"), ("B5452F", "EE8048"), ("C9922F", "F8D464"))[tone])
        for x, y, tall in ((0.345, 0.772, 0.075), (0.375, 0.778, 0.050), (0.655, 0.765, 0.060), (0.86, 0.785, 0.085), (0.005, 0.79, 0.07)):
            self.toadstool(x, y, tall)
        near = self.edge([0.775, 0.765, 0.78, 0.765, 0.755], 0.005)
        self.land(near, "C9B068", "8F8C54", 0.25)
        self.dabs(near, 240, ["E0702F", "F0A83C", "C4482F", "F8D464", "B98A3F"], 0.005, 0.23, 0.0075)

    def penguin(self):
        """Ice, snow and a quiet cold sea."""
        self.land(self.edge([0.50, 0.46, 0.52, 0.45, 0.50], 0.020, 40), "B9CCE4", "D6E0EC", 0.12, 0.45, 0.5, 0.4)
        self.sea(0.585, "3F7FB0", "8CC8DC", 0.20, 0.6)

        def berg(x, foot, size, points, haze):
            f = self.frame(x, foot, size)
            self.shape(f(*points), "FFFFFF", "BFDDF0", angle=1.0, haze=haze)
            n = len(points) // 2
            cut = points[n]
            self.shape(f(cut, *points[n + 1 :], (cut[0] * 0.6, 0)), "9CC4E4", "7FB0D8", angle=1.2, haze=haze, crisp=0.5)
            low = [p[0] for p in points]
            self.line(f((min(low), 0.0), (0, -0.02), (max(low), 0.0)), size * 0.06, "5FB8D0", haze=haze)

        berg(0.13, 0.615, 0.15, [(-0.8, 0), (-0.62, 0.35), (-0.30, 0.50), (-0.05, 1.0), (0.22, 0.62), (0.55, 0.45), (0.85, 0)], 0.20)
        berg(0.60, 0.605, 0.10, [(-0.9, 0), (-0.7, 0.55), (-0.2, 0.7), (0.15, 1.0), (0.5, 0.6), (0.8, 0.5), (1.0, 0)], 0.26)
        berg(0.86, 0.645, 0.24, [(-0.62, 0), (-0.50, 0.40), (-0.24, 0.55), (-0.02, 1.0), (0.20, 0.70), (0.42, 0.55), (0.70, 0)], 0.05)
        berg(0.33, 0.655, 0.105, [(-0.9, 0), (-0.65, 0.5), (-0.2, 0.62), (0.05, 0.98), (0.35, 0.5), (0.9, 0)], 0.06)
        for x, y, r in ((0.47, 0.68, 0.045), (0.60, 0.70, 0.06), (0.20, 0.705, 0.055), (0.73, 0.70, 0.04), (0.385, 0.725, 0.05)):
            self.disc(x, y + r * 0.10, r, r * 0.20, "6FB0D0", crisp=0.4)
            self.disc(x, y, r, r * 0.19, "FBFDFF", shade="D3E4F2")
        near = self.edge([0.755, 0.745, 0.775, 0.765, 0.735], 0.006)
        self.land(near + 0.012, "8CBADC", "7FB0D8", 0.02)
        rim = self.below(near) * (1 - self.below(near + 0.028, 10))
        self.land(near, "FFFFFF", "C9D9EC", 0.28, 0, 0.5)
        self.lay(rim * 0.7, self.land_color("FFFFFF") * 0.96 + 0.04, 0, 0.5)
        for x, tall in ((0.035, 0.15), (0.095, 0.10), (0.965, 0.17)):
            y = near[int(x * (W - 1))] + 0.03
            self.pine(x, y, tall, "4F7F84", 0.05)
            for k in (0.25, 0.5, 0.78):
                self.disc(x, y - tall * k - tall * 0.06, tall * 0.14 * (1.05 - k), tall * 0.035, "FFFFFF")
        self.dabs(near, 90, ["FFFFFF", "D9E8F8", "BFD6F0"], 0.03, 0.24, 0.005)

    def axolotl(self):
        """A still lagoon with lotus flowers."""
        for x, top, wide, haze in ((0.12, 0.44, 0.17, 0.60), (0.35, 0.50, 0.12, 0.64), (0.72, 0.42, 0.18, 0.58), (0.95, 0.47, 0.13, 0.50)):
            d = np.abs(self.u[0] - x) / wide
            line = np.where(d < 1, top + (0.64 - top) * d**2.1, 0.9) + self.edge([0, 0], 0.012, 60)
            self.land(line, "7FB0A8", "A3C8B4", 0.2, haze)
        shore = self.edge([0.595, 0.605, 0.61, 0.60, 0.59], 0.012, 40)
        self.land(shore, "6FA584", "8CB98C", 0.05, 0.26)
        self.mist(0.605, 0.022, 0.4)
        self.sea(0.625, "3F9C9C", "8FDCC8", 0.16, 0.5)

        def pad(x, y, r):
            a = np.linspace(0.35, 2 * np.pi - 0.05, 24)
            tone = ["6FB070", "84C07A", "5FA070"][self.rng.integers(3)]
            self.disc(x, y + r * 0.07, r * 1.02, r * 0.34, "2F7C7C", crisp=0.3)
            self.shape(np.vstack([[x, y], np.column_stack([x + np.cos(a) * r * H / W, y + np.sin(a) * r * 0.33])]), tone, "4F9468")
            for t in np.linspace(0.8, 5.6, 6):
                self.line([(x, y), (x + np.cos(t) * r * 0.45 * H / W, y + np.sin(t) * r * 0.15), (x + np.cos(t) * r * 0.88 * H / W, y + np.sin(t) * r * 0.29)], r * 0.03, "B3DC9C", crisp=0.5)

        def lotus(x, y, r):
            for a, tall, color in (
                (-1.15, 0.75, "E87FA8"), (1.15, 0.75, "E87FA8"), (-0.72, 0.98, "F4A0C0"), (0.72, 0.98, "F4A0C0"),
                (-0.34, 1.12, "FBBDD4"), (0.34, 1.12, "FBBDD4"), (0, 1.18, "FFD9E6"),
            ):
                ux, uy = np.sin(a) * H / W, -np.cos(a)
                px, py = np.cos(a) * H / W, np.sin(a)
                t = np.linspace(0, 1, 9)
                wide = np.sin(np.pi * t**0.8) * 0.26
                edge = [(x + (ux * q + px * k) * r * (tall if True else 1), y + (uy * q + py * k) * r * tall) for q, k in zip(t, wide)]
                back = [(x + (ux * q - px * k) * r * tall, y + (uy * q - py * k) * r * tall) for q, k in zip(t[::-1], wide[::-1])]
                self.shape(edge + back, color, "E07AA4" if abs(a) > 1 else None, angle=a + 1.5)
            self.disc(x, y - r * 0.12, r * 0.18, r * 0.10, "F8D468")

        for y in np.sort(self.rng.uniform(0.655, 0.765, 42)):
            x = self.rng.uniform(0, 1)
            if 0.42 < x < 0.50:
                continue
            r = 0.012 + (y - 0.64) * 0.42
            pad(x, y, r)
            if self.rng.uniform() < 0.36:
                lotus(x + 0.003, y - r * 0.05, r * 0.85)
        lotus(0.30, 0.745, 0.075)
        lotus(0.745, 0.735, 0.065)
        for x, tall in [(0.008 + i * 0.011, 0.20 + 0.06 * np.sin(i * 2.3)) for i in range(8)] + [(0.915 + i * 0.011, 0.24 + 0.06 * np.sin(i * 1.9)) for i in range(8)]:
            bend = self.rng.uniform(-0.012, 0.012)
            foot = 0.80
            self.line([(x, foot), (x + bend * 0.3, foot - tall * 0.5), (x + bend, foot - tall)], [0.008, 0.007, 0.003], "6FA468", angle=1.5)
            if self.rng.uniform() < 0.6:
                self.line([(x + bend * 0.8, foot - tall * 0.80), (x + bend * 0.9, foot - tall * 0.9), (x + bend, foot - tall)], 0.015, "9A6B4C", angle=1.5)
        near = self.edge([0.775, 0.77, 0.79, 0.78, 0.76], 0.005)
        self.land(near, "97C688", "4F9074", 0.25)
        self.dabs(near, 130, ["F7B3CC", "FFFFFF", "FBE28C", "B3E8DC"])

    def cloud(self):
        """Land made of clouds, and islands that float."""
        white, shade = rgb(self.look["cloud"][0]), rgb(self.look["cloud"][1])

        def bank(line, size, haze, count):
            self.lay(self.below(line + size * 0.25, 10), self.misty(shade * 0.35 + white * 0.65, haze), 0, 0.1)
            xs = self.rng.uniform(-0.03, 1.03, count)
            for x in xs:
                y = line[int(np.clip(x, 0, 1) * (W - 1))] + self.rng.uniform(0, size * 0.5)
                at, mask, dx, dy = self.blob(x, y, size * self.rng.uniform(0.8, 1.5), size * self.rng.uniform(0.55, 0.9), 0.25, 0.35)
                lit = np.clip(0.62 - dy * 0.50 - dx * 0.10, 0, 1)[..., None]
                self.lay(mask * 0.9, self.misty(shade + (white - shade) * lit, haze), np.arctan2(dx, -dy) * 0.6, 0.1, at)

        bank(self.edge([0.57, 0.55, 0.59, 0.56, 0.55], 0.01), 0.06, 0.35, 40)

        def island(x, y, size, tall, haze=0.0):
            f = self.frame(x, y, size)
            self.shape(f((-1, 0), (-0.72, -0.28), (-0.42, -0.42), (-0.20, -0.85), (0.02, -0.62), (0.26, -0.72), (0.55, -0.32), (1, 0)), "B59A94", "7F7390", angle=1.3, haze=haze)
            self.disc(x, y, size, size * 0.17, "A9D08C", shade="7FB078", haze=haze)
            self.tree(x - size * 0.28 * H / W, y + 0.004, tall)
            self.tree(x + size * 0.25 * H / W, y + 0.006, tall * 0.68)
            return f

        island(0.28, 0.50, 0.090, 0.12, 0.16)
        f = island(0.775, 0.455, 0.145, 0.14, 0.04)
        for s, wide in ((0.05, 0.10), (0.085, 0.05)):
            self.line(f((s, 0.02), (s + 0.01, -0.5), (s, -1.25)), 0.145 * wide, "D6F0FA", angle=1.5)
        # A rainbow from one bank to the other.
        r = np.hypot((self.u - 0.50) * W / H, (self.v - 0.70)) / 0.34
        for i, color in enumerate(["F28B82", "F7B46C", "FBE38C", "A8DCA0", "8CC4F0", "B8A4EC"]):
            ring = np.clip(1 - np.abs(r - (1 - i * 0.030)) / 0.018, 0, 1) * (self.v < 0.66)
            self.lay(ring * (0.28 if self.dark else 0.55), rgb(color), 0.5, 0.3)
        bank(self.edge([0.645, 0.655, 0.67, 0.655, 0.635], 0.01), 0.075, 0.12, 46)
        near = self.edge([0.745, 0.745, 0.76, 0.75, 0.73], 0.006)
        bank(near, 0.085, 0.0, 70)
        bank(near + 0.085, 0.095, 0.0, 60)
        bank(near + 0.175, 0.110, 0.0, 50)
        low = np.clip((self.v - 0.80) / 0.22, 0, 1)
        self.lay(low * 0.30, shade * 0.6 + white * 0.4, 0, 0.1)
        self.dabs(near, 70, ["FFFFFF", "FFE9A8", "F7D2E4"], 0.05, 0.24, 0.005)

    def ghost(self):
        """A crooked hill that is only a little spooky."""
        self.land(self.edge([0.52, 0.47, 0.54, 0.46, 0.52], 0.010), "9C90BC", "B4A6C4", 0.2, 0.52)
        self.land(self.edge([0.60, 0.585, 0.625, 0.60, 0.575], 0.008), "8A80AC", "A294B4", 0.15, 0.22)
        d = np.clip(np.abs(self.u[0] - 0.755) / 0.26, 0, 1)
        hill = np.where(d < 1, 0.79 - 0.225 * (np.cos(d * np.pi) + 1) / 2, 1.2)
        self.land(hill, "A3A886", "7C8880", 0.15, 0.06)
        f = self.frame(0.755, 0.572, 0.235)
        self.shape(f((-0.27, 0), (0.25, 0), (0.28, 0.42), (-0.24, 0.42)), "8C7AA8", "6A5A8C", angle=1.5)
        self.shape(f((-0.36, 0.40), (-0.10, 0.70), (0.24, 0.69), (0.40, 0.40)), "5A4C78", "463A62")
        self.shape(f((0.06, 0.42), (0.25, 0.42), (0.28, 0.80), (0.09, 0.82)), "9684B0", "77669A", angle=1.5)
        self.shape(f((0.00, 0.80), (0.215, 1.16), (0.35, 0.77)), "5A4C78", "463A62")
        self.shape(f((-0.20, 0.55), (-0.12, 0.55), (-0.13, 0.78), (-0.205, 0.78)), "6B5C88")
        for a, y, w, h in ((-0.17, 0.20, 0.09, 0.12), (0.10, 0.20, 0.09, 0.12), (0.145, 0.55, 0.075, 0.13)):
            self.window(f, a, y, a + w, y + h, "FBE3A0")
            self.line(f((a + w / 2, y), (a + w / 2, y + h / 2), (a + w / 2, y + h)), 0.003, "4A3E66")
            self.line(f((a, y + h / 2), (a + w / 2, y + h / 2), (a + w, y + h / 2)), 0.003, "4A3E66")
        self.shape(f((-0.055, 0), (0.055, 0), (0.05, 0.17), (0, 0.21), (-0.05, 0.17)), "4A3E66")
        path = np.linspace(0, 1, 12)
        self.line([(0.755 - 0.13 * p + 0.030 * np.sin(p * 9), 0.575 + 0.21 * p) for p in path], 0.008 + 0.026 * path, "D3C4C8", crisp=0.2)

        def bare(x, foot, tall, flip=1):
            g = self.frame(x, foot, tall)
            k = lambda *pts: g(*[(a * flip, b) for a, b in pts])
            self.line(k((0, 0), (0.05, 0.25), (-0.02, 0.50), (0.06, 0.74)), np.array([0.115, 0.075, 0.055, 0.030]) * tall, "5F5068", angle=1.5)
            for pts, wide in (
                ([(0.02, 0.40), (0.20, 0.54), (0.24, 0.70), (0.38, 0.78)], 0.038),
                ([(0.0, 0.50), (-0.18, 0.62), (-0.20, 0.78), (-0.33, 0.88)], 0.036),
                ([(0.05, 0.70), (0.16, 0.84), (0.13, 0.98)], 0.024), ([(0.05, 0.70), (-0.06, 0.86), (-0.03, 1.0)], 0.022),
                ([(0.23, 0.62), (0.36, 0.62), (0.44, 0.56)], 0.018), ([(-0.19, 0.70), (-0.34, 0.68), (-0.42, 0.74)], 0.018),
            ):
                self.line(k(*pts), np.linspace(1, 0.35, len(pts)) * wide * tall, "5F5068", angle=1.0)

        self.mist(0.69, 0.030, 0.35)
        bare(0.265, 0.735, 0.24)
        bare(0.945, 0.765, 0.36, -1)
        bare(0.045, 0.765, 0.30)

        def pumpkin(x, y, r):
            for a in (-0.62, 0.62, -0.34, 0.34, 0):
                self.disc(x + a * r * H / W, y, r * 0.52, r * (0.74 - abs(a) * 0.15), "F0903C" if a else "F8A850", shade="C9642F")
            self.line([(x, y - r * 0.6), (x + r * 0.05, y - r * 0.85), (x + r * 0.16, y - r * 1.0)], r * 0.20, "6F8C5C")

        for x, y, r in ((0.335, 0.765, 0.030), (0.375, 0.772, 0.020), (0.865, 0.765, 0.028), (0.60, 0.755, 0.020), (0.105, 0.775, 0.024)):
            pumpkin(x, y, r)
        near = self.edge([0.775, 0.765, 0.785, 0.77, 0.755], 0.005)
        self.land(near, "A9B48C", "64807A", 0.25)
        self.dabs(near, 130, ["C9B3F0", "F7EFE0", "F0A860", "9FD0C4"])

    def drop(self):
        """Falls that come down between green cliffs."""
        self.land(self.edge([0.45, 0.40, 0.44, 0.41, 0.46], 0.014, 60), "8FAFB4", "A9C4BC", 0.2, 0.58)
        d = np.abs(self.u[0] - 0.475) / 0.20
        ledge = np.where(d < 1, 0.415 + 0.10 * np.clip(d - 0.30, 0, 1) ** 1.2, 1.2) + self.edge([0, 0], 0.012, 50)
        self.land(ledge, "86A796", "7C9C9C", 0.2, 0.28, 0.8, 0.6)
        for side, tops in ((-1, (0.33, 0.36, 0.44, 0.60)), (1, (0.60, 0.40, 0.32, 0.28))):
            xs = np.array((0.0, 0.17, 0.30, 0.385)) if side < 0 else np.array((0.565, 0.64, 0.80, 1.0))
            line = np.interp(self.u[0], xs, tops, left=tops[0] if side < 0 else 1.2, right=1.2 if side < 0 else tops[-1])
            line += self.edge([0, 0], 0.012, 50)
            self.land(line, "8CA39C", "6F8A8C", 0.3, 0.14, 0.8, 0.7)
            mask = self.below(line)
            cracks = np.clip(self.noise(30, 150) * 1.6 - 0.1, 0, 1)
            self.lay(mask * cracks * 0.5, self.land_color("566F78"), 1.5, 0.8)
            moss = np.clip(self.noise(120, 40) * 2 + 0.35 - (self.v - line[None, :]) * 5, 0, 1)
            self.lay(mask * moss * 0.9, self.land_color("7FB070"), 0.3, 0.7)
        # The far fall in the gap, and smaller ones from the sides.
        def fall(x, wide, top, foot, part=1.0):
            half = wide * (0.5 + 0.18 * np.clip((self.v - top) / (foot - top), 0, 1))
            wave = 0.10 * wide * self.noise(40, 200, 2)
            mask = np.clip((half + wave - np.abs(self.u - x)) * 110, 0, 1) * np.clip((self.v - top) * 90, 0, 1) * (self.v < foot)
            strand = np.clip(0.55 + self.noise(12, 260, 2) * 0.6, 0, 1)[..., None]
            color = self.land_color("8CC8E0") * (1 - strand) + (rgb(self.look["cloud"][0]) * 0.9 + 0.08) * strand
            self.lay(mask * part, color, 1.57, 0.9)

        fall(0.475, 0.105, 0.42, 0.685)
        fall(0.255, 0.028, 0.43, 0.68, 0.9)
        fall(0.745, 0.034, 0.37, 0.69, 0.9)
        self.sea(0.672, "4FA3B8", "9CE0DC", 0.10, 0.7)
        for x, wide in ((0.475, 0.11), (0.255, 0.045), (0.745, 0.05)):
            spray = np.exp(-(((self.u - x) / wide) ** 2) - ((self.v - 0.672) / 0.032) ** 2)
            self.lay(spray * 0.85, rgb(self.look["cloud"][0]), 0, 0.2)
        for x, y, r in ((0.36, 0.72, 0.026), (0.60, 0.715, 0.022), (0.66, 0.745, 0.030), (0.30, 0.745, 0.020)):
            self.disc(x, y, r, r * 0.62, "93A39F", shade="5F777C")
            self.disc(x, y - r * 0.30, r * 0.8, r * 0.28, "8CBC78")
        for x, foot, tall in ((0.05, 0.79, 0.26), (0.94, 0.79, 0.30)):
            self.tree(x, foot, tall, "4F8F68", "9FD080")
        near = self.edge([0.775, 0.77, 0.79, 0.78, 0.755], 0.005)
        for x in np.concatenate([self.rng.uniform(0.0, 0.16, 12), self.rng.uniform(0.82, 1.0, 12)]):
            y = near[int(x * (W - 1))] + 0.015
            for a in np.linspace(-1.1, 1.1, 5):
                self.line([(x, y), (x + np.sin(a) * 0.016, y - 0.040 * np.cos(a * 0.7)), (x + np.sin(a) * 0.034, y - 0.050 * np.cos(a))], [0.007, 0.006, 0.002], ["6FB070", "8CC87C"][self.rng.integers(2)], angle=1.2)
        self.land(near, "93C67F", "4F8F70", 0.25)
        self.dabs(near, 130, ["A8D8F8", "FFFFFF", "F7C9E0", "FBE28C"])
