"""Puts an iPhone or an iPad round each screen, with a headline over it.

Reads build/store_raw, writes ios/fastlane/screenshots: the exact sizes App
Store Connect takes, RGB without an alpha channel. Run by take.py.
"""

import sys
from functools import cache
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "build" / "store_raw"
OUT = ROOT / "ios" / "fastlane" / "screenshots"
PAPER = ROOT / "assets" / "things" / "paint_page.webp"
NUNITO = ROOT / "assets" / "fonts" / "Nunito-Black.ttf"
FONTS = {
    "ja": ROOT / "build" / "fonts" / "MPLUSRounded1c-Black.ttf",
    "ko": ROOT / "build" / "fonts" / "Jua-Regular.ttf",
}
# The clock of the status bar.
CLOCK = "C:/Windows/Fonts/seguisb.ttf"
INK = (38, 30, 92)

SIZES = {"iphone": (1320, 2868), "ipad": (2752, 2064)}
# Pixels a point.
SCALE = {"iphone": 3, "ipad": 2}

# In the order of the store page: what the app is for comes first.
SHOTS = ["2_pause", "1_home", "3_companion", "4_apps", "5_wallet", "6_calendar"]
LINES = {
    "en-US": [
        "Hold on.\nStill want to scroll?",
        "To-dos and spending\non one screen",
        "Every skip\ngrows your garden",
        "Block apps at\nwork and bedtime",
        "See where your\nmoney went",
        "Remember birthdays\nand bills",
    ],
    "vi": [
        "Khoan đã,\nlướt nữa à?",
        "Việc hôm nay,\ntiền hôm nay",
        "Mỗi lần không lướt,\nvườn thêm một mầm",
        "Chặn app lúc làm\nvà lúc ngủ",
        "Tháng này\ntiêu vào đâu?",
        "Không quên sinh nhật,\nkhông quên hoá đơn",
    ],
    "ja": [
        "そのSNS、\n今ひらく？",
        "やることと支出を\nひとつの画面に",
        "SNSを見なかった分、\n庭に緑が増える",
        "仕事中と寝る前は\nアプリをブロック",
        "今月、何に\n使った？",
        "誕生日も支払いも\n忘れない",
    ],
    "ko": [
        "잠깐,\n정말 열 거예요?",
        "할 일과 지출을\n한 화면에",
        "SNS를 넘길 때마다\n정원이 자라요",
        "일할 때, 잘 때\n앱 차단",
        "이번 달 돈,\n어디에 썼지?",
        "생일도 납부일도\n잊지 않게",
    ],
    "de-DE": [
        "Moment. Wirklich\nschon wieder?",
        "Aufgaben und Ausgaben\nauf einen Blick",
        "Jedes Nein lässt\nden Garten wachsen",
        "Bei der Arbeit und\nnachts gesperrt",
        "Wo ist das Geld\ngeblieben?",
        "Geburtstage und\nRechnungen im Blick",
    ],
    "es-ES": [
        "Espera.\n¿Otra vez?",
        "Tareas y gastos\nen una pantalla",
        "Cada vez que pasas,\ncrece tu jardín",
        "Bloquea apps al\ntrabajar y dormir",
        "¿En qué se fue\nel dinero?",
        "Cumpleaños y pagos,\nsin olvidos",
    ],
}


@cache
def status_bar(device: str, color: tuple[int, int, int]) -> Image.Image:
    """The clock, signal, Wi-Fi and battery, and the home indicator."""
    width, height = SIZES[device]
    u = SCALE[device] * 2
    layer = Image.new("RGBA", (width * 2, height * 2), (*color, 0))
    draw = ImageDraw.Draw(layer)
    solid = (*color, 255)
    faint = (*color, 100)
    phone = device == "iphone"
    middle = (32.5 if phone else 16) * u
    k = u * (1 if phone else 0.78)
    font = ImageFont.truetype(CLOCK, round(17 * k))
    if phone:
        draw.text((82 * u, middle), "9:41", font=font, fill=solid, anchor="mm")
        x = width * 2 - 120 * u
    else:
        draw.text((24 * u, middle), "9:41", font=font, fill=solid, anchor="lm")
        x = width * 2 - 88 * u
    # Signal
    for bar in range(4):
        tall = (4 + bar * 2.7) * k
        left = x + bar * 4.8 * k
        draw.rounded_rectangle((left, middle + 6 * k - tall, left + 3.2 * k, middle + 6 * k), k, fill=solid)
    # Wi-Fi: arcs of one circle round its foot
    foot = (x + 33 * k, middle + 6.2 * k)
    for radius in (12, 8, 4):
        box = (foot[0] - radius * k, foot[1] - radius * k, foot[0] + radius * k, foot[1] + radius * k)
        if radius == 4:
            draw.pieslice(box, 225, 315, fill=solid)
        else:
            draw.arc(box, 225, 315, fill=solid, width=round(2.5 * k))
    # Battery
    left = x + 50 * k
    draw.rounded_rectangle((left, middle - 6.5 * k, left + 25 * k, middle + 6.5 * k), 4 * k, outline=faint, width=round(1.1 * k))
    draw.rounded_rectangle((left + 2 * k, middle - 4.5 * k, left + 23 * k, middle + 4.5 * k), 2.5 * k, fill=solid)
    draw.rounded_rectangle((left + 26 * k, middle - 2 * k, left + 27.5 * k, middle + 2 * k), 0.8 * k, fill=faint)
    return layer.resize((width, height), Image.LANCZOS)


@cache
def home_line(device: str, color: tuple[int, int, int]) -> Image.Image:
    width, height = SIZES[device]
    u = SCALE[device] * 2
    layer = Image.new("RGBA", (width * 2, height * 2), (*color, 0))
    half = (72 if device == "iphone" else 150) * u
    ImageDraw.Draw(layer).rounded_rectangle(
        (width - half, height * 2 - 13 * u, width + half, height * 2 - 8 * u), 2.5 * u, fill=(*color, 255)
    )
    return layer.resize((width, height), Image.LANCZOS)


def ink_over(screen: Image.Image, box: tuple[int, int, int, int]) -> tuple[int, int, int]:
    light = ImageOps.grayscale(screen.crop(box)).resize((1, 1), Image.BOX).getpixel((0, 0))
    return (255, 255, 255) if light < 165 else (16, 14, 28)


def device_of(screen: Image.Image, device: str) -> Image.Image:
    """[screen] inside the device, with its edge and buttons, see-through
    round it."""
    width, height = screen.size
    u = SCALE[device]
    phone = device == "iphone"
    screen = screen.convert("RGBA")
    strip = (0, 0, width, (54 if phone else 26) * u)
    screen.alpha_composite(status_bar(device, ink_over(screen, strip)))
    foot = (width // 2 - 60 * u, height - 16 * u, width // 2 + 60 * u, height - 4 * u)
    screen.alpha_composite(home_line(device, ink_over(screen, foot)))

    # Glass edge, metal edge, and how far the buttons stand out.
    glass, metal, out = ((9, 5, 3) if phone else (20, 4, 2))
    radius = (60 if phone else 22) * u
    edge = (glass + metal + out) * u
    full = (width + edge * 2, height + edge * 2)
    s = 2
    body = Image.new("RGBA", (full[0] * s, full[1] * s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(body)

    def rounded(inset: float, corner: float, fill: tuple[int, int, int]) -> None:
        i = inset * u * s
        draw.rounded_rectangle((i, i, full[0] * s - i, full[1] * s - i), corner * s, fill=(*fill, 255))

    side = (112, 108, 118)
    if phone:
        for top, tall, right in [(186, 34, False), (248, 64, False), (328, 64, False), (270, 104, True)]:
            x0 = full[0] - edge if right else 0
            draw.rounded_rectangle(
                (x0 * s, (edge + top * u) * s, (x0 + edge) * s, (edge + (top + tall) * u) * s), 2.5 * u * s, fill=(*side, 255)
            )
    outer = radius + (glass + metal) * u
    rounded(out, outer, (88, 85, 94))
    rounded(out + 1, outer - u, (196, 192, 200))
    rounded(out + 2.2, outer - 2.2 * u, (126, 122, 132))
    rounded(out + metal, radius + glass * u, (6, 6, 8))
    body = body.resize(full, Image.LANCZOS)

    mask = Image.new("L", (width * s, height * s), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, width * s, height * s), radius * s, fill=255)
    body.paste(screen, (edge, edge), mask.resize((width, height), Image.LANCZOS))
    if phone:
        island = Image.new("L", (126 * u * s, 37 * u * s), 0)
        ImageDraw.Draw(island).rounded_rectangle((0, 0, 126 * u * s, 37 * u * s), 18.5 * u * s, fill=255)
        body.paste((0, 0, 0, 255), (edge + width // 2 - 63 * u, edge + 14 * u), island.resize((126 * u, 37 * u), Image.LANCZOS))
    return body


def page_of(size: tuple[int, int], number: int) -> Image.Image:
    """The app's painted paper; turned over so no two pages look alike."""
    paper = Image.open(PAPER).convert("RGB")
    if number % 2:
        paper = ImageOps.mirror(paper)
    if number % 3 == 0:
        paper = ImageOps.flip(paper)
    return ImageOps.fit(paper, size)


def frame(screen: Image.Image, text: str, device: str, language: str, number: int) -> Image.Image:
    size = width, height = SIZES[device]
    phone = device == "iphone"
    page = page_of(size, number).convert("RGBA")
    if not phone:
        text = text.replace("\n", "" if language == "ja" else " ")

    tall = height * (0.043 if phone else 0.058)
    draw = ImageDraw.Draw(page)
    while True:
        font = ImageFont.truetype(str(FONTS.get(language, NUNITO)), round(tall))
        box = draw.multiline_textbbox((0, 0), text, font=font, anchor="ma", spacing=tall * 0.12)
        if box[2] - box[0] <= width * 0.9:
            break
        tall *= 0.97
    room = height * (0.158 if phone else 0.135)
    draw.multiline_text(
        (width / 2, (room - (box[3] - box[1])) / 2 - box[1] + height * 0.008), text, font=font, fill=INK,
        anchor="ma", align="center", spacing=tall * 0.12,
    )

    body = device_of(screen, device)
    shown = height - room - height * (0.022 if phone else 0.035)
    scale = shown / body.height
    body = body.resize((round(body.width * scale), round(shown)), Image.LANCZOS)
    left, top = (width - body.width) // 2, round(room)
    shadow = Image.new("RGBA", size, (*INK, 0))
    shadow.paste((*INK, 120), (left, top + round(height * 0.008)), body.getchannel("A"))
    page.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(height * 0.009)))
    page.alpha_composite(body, (left, top))

    if number == 1:
        # The companion itself steps out of the screen it stops you on.
        friend = Image.open(RAW / f"{language}.png").convert("RGBA")
        wide = round(width * (0.52 if phone else 0.27))
        friend = friend.resize((wide, round(friend.height * wide / friend.width)), Image.LANCZOS)
        foot = round(height * (0.865 if phone else 0.95))
        spot = (round(width * (0.46 if phone else 0.725)), foot - friend.height)
        page.alpha_composite(friend, (min(spot[0], width - wide), spot[1]))
    return page.convert("RGB")


def main(languages: list[str]) -> None:
    for language in languages:
        folder = OUT / language
        folder.mkdir(parents=True, exist_ok=True)
        for device, size in SIZES.items():
            for number, (shot, text) in enumerate(zip(SHOTS, LINES[language]), 1):
                source = Image.open(RAW / f"{language}-{device}-{shot}.png").convert("RGB")
                assert source.size == size, (source.size, size)
                target = folder / f"{device}_{number}_{shot[2:]}.png"
                frame(source, text, device, language, number).save(target, optimize=True)
        print(f"{language}: framed", flush=True)


if __name__ == "__main__":
    main(sys.argv[1:] or list(LINES))
