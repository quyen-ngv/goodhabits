"""Puts a headline over each screen drawn by store_shots_test.dart.

Reads build/store_raw, writes ios/fastlane/screenshots: the exact sizes App
Store Connect takes, RGB without an alpha channel.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "build" / "store_raw"
OUT = ROOT / "ios" / "fastlane" / "screenshots"
PAPER = ROOT / "assets" / "things" / "paint_page.webp"
FONT = ROOT / "assets" / "fonts" / "Nunito-Black.ttf"
INK = (38, 30, 92)

SIZES = {"iphone": (1320, 2868), "ipad": (2064, 2752)}

# In the order of the store page: what the app is for comes first.
SHOTS = ["2_pause", "1_home", "3_companion", "4_apps", "5_wallet", "6_calendar"]
LINES = {
    "en-US": [
        "A pause before\nevery feed",
        "Your day\non one page",
        "Scroll less,\nwatch it grow",
        "You choose the apps\nand the hours",
        "Write a line,\nsee where it goes",
        "See what\nis coming",
    ],
    "vi": [
        "Dừng một nhịp\ntrước khi lướt",
        "Cả ngày của bạn\ntrên một trang",
        "Bớt lướt mạng,\nbạn nhỏ lớn lên",
        "Bạn chọn ứng dụng\nvà khung giờ",
        "Ghi một dòng,\nbiết tiền đi đâu",
        "Biết trước\nngày sắp tới",
    ],
}


def frame(screen: Image.Image, text: str, size: tuple[int, int]) -> Image.Image:
    width, height = size
    page = ImageOps.fit(Image.open(PAPER).convert("RGB"), size)

    font = ImageFont.truetype(str(FONT), round(height * 0.041))
    draw = ImageDraw.Draw(page)
    draw.multiline_text(
        (width / 2, height * 0.035), text, font=font, fill=INK,
        anchor="ma", align="center", spacing=height * 0.004,
    )

    top = round(height * 0.165)
    shown_height = height - top - round(height * 0.03)
    shown_width = round(shown_height * width / height)
    left = (width - shown_width) // 2
    radius = round(shown_width * (0.11 if height > 2 * width else 0.035))
    edge = round(shown_width * 0.016)

    box = (left - edge, top - edge, left + shown_width + edge, top + shown_height + edge)
    shadow = Image.new("L", size, 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        (box[0], box[1] + edge, box[2], box[3] + edge), radius + edge, fill=110
    )
    page.paste(INK, mask=shadow.filter(ImageFilter.GaussianBlur(edge * 2)))
    ImageDraw.Draw(page).rounded_rectangle(box, radius + edge, fill=(24, 20, 48))

    mask = Image.new("L", (shown_width * 2, shown_height * 2), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, shown_width * 2, shown_height * 2), radius * 2, fill=255
    )
    page.paste(
        screen.convert("RGB").resize((shown_width, shown_height), Image.LANCZOS),
        (left, top),
        mask.resize((shown_width, shown_height), Image.LANCZOS),
    )
    return page


def main() -> None:
    for language, lines in LINES.items():
        folder = OUT / language
        folder.mkdir(parents=True, exist_ok=True)
        for device, size in SIZES.items():
            for number, (shot, text) in enumerate(zip(SHOTS, lines), 1):
                source = Image.open(RAW / f"{language}-{device}-{shot}.png")
                assert source.size == size, (source.size, size)
                target = folder / f"{device}_{number}_{shot[2:]}.png"
                frame(source, text, size).save(target, optimize=True)
                print(target.relative_to(ROOT))


if __name__ == "__main__":
    main()
