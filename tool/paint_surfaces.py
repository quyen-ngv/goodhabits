"""Paints the surfaces of the app itself: its page and its lead colour.

    python tool/paint_surfaces.py [name ...] [--out DIR]

Each is a stretch of open sky with nothing in it, painted with the brushes
of the sceneries (see paint_scenes.py): `paint_page` and `paint_night` lie
behind every screen and, thinned, on its cards and boxes; `paint_lead` is
the evening indigo of buttons and hero cards, and `paint_leather` and
`paint_lining` the wallet; these are kept dark enough for white words.
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd

import paint_scenes as scenes
from paint_scenes import rgb


class Surface(scenes.Scene):
    def __init__(self, size, seed):
        scenes.W, scenes.H = self.w, self.h = size
        self.rng = np.random.default_rng(seed)
        self.y, self.x = np.mgrid[0 : self.h, 0 : self.w].astype(float)
        self.u, self.v = self.x / self.w, self.y / self.h

    def paint(self, ramp, patches, part, brush, vivid):
        """[ramp] from top to bottom, with drifts of [patches] in it."""
        where = np.clip(self.v * 0.8 + self.u * 0.2 + self.noise(260, 120, 2) * 0.13, 0, 1)
        stops = np.linspace(0, 1, len(ramp))
        colors = np.stack([rgb(c) for c in ramp])
        self.base = np.dstack([np.interp(where, stops, colors[:, i]) for i in range(3)])
        for code in patches:
            drift = np.clip(self.noise(230, 90, 3) * 1.5 - 0.25, 0, 1)[..., None] * part
            self.base = self.base * (1 - drift) + rgb(code) * drift
        self.angle = self.noise(420, 260, 2) * 0.55 - 0.18
        everywhere = np.ones((self.h, self.w))
        canvas = nd.gaussian_filter(self.base, (10, 10, 0))
        self.stroke_over(canvas, 130 * brush, 36 * brush, 21 * brush, everywhere, 0.30, vivid, 0.80)
        self.stroke_over(canvas, 64 * brush, 17 * brush, 15 * brush, everywhere * 0.75, 0.34, vivid * 0.9, 0.70)
        self.stroke_over(canvas, 30 * brush, 8 * brush, 13 * brush, everywhere * 0.45, 0.34, vivid * 0.9, 0.65)
        # The tooth of the paper would look like dust on so pale a colour.
        return np.clip(canvas if self.base.mean() > 0.7 else self.tooth(canvas), 0, 1)


SURFACES = {
    # size, seed, ramp, drifts of colour, how strong, brush, liveliness
    "paint_page": ((540, 1170), 4, ["E3EAFF", "EBE4FF", "F7E6F7", "FFEFE6"], ["FFFFFF", "D9D2FF", "FFDDE9", "FFF1E2"], 0.55, 1.15, 0.026),
    "paint_night": ((540, 1170), 4, ["191A33", "1B1730", "1E1630", "221829"], ["2B2858", "13132A", "3A2346", "1A2A4A"], 0.45, 1.15, 0.045),
    "paint_lead": ((768, 480), 9, ["6C63F0", "6A4FEC", "5A3ADB", "4A2FC4"], ["8A55E0", "4D6CEB", "3F2BB4", "A050CC"], 0.66, 1.0, 0.045),
    # The two pockets of the wallet: worn leather, and a deep green lining.
    "paint_leather": ((768, 480), 12, ["A9683F", "96573A", "824833", "6C392C"], ["B97A45", "7C3F30", "A05A48", "5F3328"], 0.60, 1.0, 0.05),
    "paint_lining": ((768, 480), 15, ["3D7F78", "2F6C6C", "265A62", "1F4854"], ["4E9180", "235066", "2F6F5C", "1B3D50"], 0.60, 1.0, 0.05),
}


def work(job):
    name, out = job
    size, seed, *look = SURFACES[name]
    picture = Surface(size, seed).paint(*look)
    image = Image.fromarray((picture * 255).astype(np.uint8), "RGB")
    image.save(Path(out) / f"{name}.webp", quality=86, method=6)
    return name


if __name__ == "__main__":
    args = sys.argv[1:]
    out = "assets/things"
    if "--out" in args:
        at = args.index("--out")
        out = args[at + 1]
        del args[at : at + 2]
    Path(out).mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(3) as pool:
        for done in pool.map(work, [(name, out) for name in args or SURFACES]):
            print(done, flush=True)
