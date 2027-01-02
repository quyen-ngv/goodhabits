"""Takes the App Store screenshots: draws the app, then puts frames round it.

    py tool/store_shots/take.py            every language
    py tool/store_shots/take.py ja de-DE   only these

It works on a copy of the project in build/store_app, where the app asks
shot_clock.dart for the time. The letters of Japanese and Korean, which the
app leaves to the phone, come from Noto Sans: put NotoSansJP[wght].ttf and
NotoSansKR[wght].ttf from github.com/google/fonts (ofl/notosansjp, ofl/notosanskr)
into build/fonts under the names in NOTO.
"""

import json
import re
import shutil
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
from pathlib import Path

from fontTools import subset
from fontTools.merge import Merger
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

import frame

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "build" / "store_raw"
LANGUAGES = list(frame.LINES)
NOTO = {"ja": "NotoSansJP%5Bwght%5D.ttf", "ko": "NotoSansKR%5Bwght%5D.ttf"}
WEIGHTS = {"Regular": 400, "Medium": 500, "SemiBold": 600, "Bold": 700, "ExtraBold": 800, "Black": 900}


def copy(language: str, device: str) -> Path:
    app = ROOT / "build" / "store_app" / f"{language}-{device}"
    shutil.rmtree(app, ignore_errors=True)
    for name in ["lib", "test/fakes", "tool/store_shots", "assets"]:
        shutil.copytree(ROOT / name, app / name)
    for name in ["pubspec.yaml", "pubspec.lock", "l10n.yaml", ".dart_tool/package_config.json", ".dart_tool/package_graph.json"]:
        if (ROOT / name).exists():
            (app / name).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(ROOT / name, app / name)
    clock = app / "tool" / "store_shots" / "shot_clock.dart"
    shutil.move(clock, app / "lib" / "shot_clock.dart")
    line = "import 'package:companion/shot_clock.dart';"
    for file in [*(app / "lib").rglob("*.dart"), *(app / "test").rglob("*.dart")]:
        text = file.read_text("utf8")
        if "DateTime.now" not in text or file.name == "shot_clock.dart":
            continue
        text = re.sub(r"\bDateTime\.now\b", "ShotClock.now", text)
        first = re.search(r"^import ", text, re.M)
        at = first.start() if first else 0
        file.write_text(text[:at] + line + "\n" + text[at:], "utf8")
    test = app / "tool" / "store_shots" / "store_shots_test.dart"
    test.write_text(test.read_text("utf8").replace("import 'shot_clock.dart';", line), "utf8")
    (app / "build" / "store_raw").mkdir(parents=True)
    return app


def add_letters(app: Path, language: str) -> None:
    """Gives the copy's Nunito the letters the made-up phone would lend it."""
    texts = (app / "lib" / "l10n" / f"app_{language}.arb").read_text("utf8")
    texts += (app / "tool" / "store_shots" / "store_shots_test.dart").read_text("utf8")
    texts += "年月日曜火水木金土午前後時分秒년월일요화수목금토오전후시분초"
    letters = {ord(letter) for letter in texts if ord(letter) > 0x2E7F}
    for name, weight in WEIGHTS.items():
        target = app / "assets" / "fonts" / f"Nunito-{name}.ttf"
        noto = TTFont(ROOT / "build" / "fonts" / NOTO[language])
        options = subset.Options(layout_features=[], notdef_outline=True)
        options.drop_tables += ["GSUB", "GPOS", "GDEF", "BASE", "vhea", "vmtx", "VORG", "STAT"]
        cutter = subset.Subsetter(options)
        cutter.populate(unicodes=letters)
        cutter.subset(noto)
        part = app / "build" / f"noto-{name}.ttf"
        instantiateVariableFont(noto, {"wght": weight}).save(part)
        own = app / "build" / f"own-{name}.ttf"
        shutil.copy(target, own)
        merged = Merger().merge([str(own), str(part)])
        for table in ("hhea", "OS/2"):
            # The lines stay as tall as with Nunito alone.
            merged[table] = TTFont(own)[table]
        merged.save(target)


def take(language: str, device: str) -> str:
    app = copy(language, device)
    if language in NOTO:
        add_letters(app, language)
    run = subprocess.run(
        f'flutter test --no-pub --update-goldens --plain-name "{language} {device}" tool/store_shots/store_shots_test.dart',
        cwd=app, shell=True, capture_output=True, text=True, encoding="utf8", errors="replace", timeout=400,
    )
    RAW.mkdir(parents=True, exist_ok=True)
    for file in (app / "build" / "store_raw").glob("*.png"):
        shutil.copy(file, RAW / file.name)
    shutil.rmtree(app, ignore_errors=True)
    return f"{language} {device}: " + ("drawn" if run.returncode == 0 else run.stdout[-2500:] + run.stderr[-500:])


if __name__ == "__main__":
    chosen = sys.argv[1:] or LANGUAGES
    # Three at a time leave the computer usable.
    with ThreadPoolExecutor(3) as pool:
        jobs = [(language, device) for language in chosen for device in frame.SIZES]
        for said in pool.map(lambda job: take(*job), jobs):
            print(said, flush=True)
    with ProcessPoolExecutor(4) as pool:
        list(pool.map(frame.main, [[language] for language in chosen]))
