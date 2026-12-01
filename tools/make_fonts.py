# creator: dawid halamoda
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "fonts_src"

DIGITS = "0123456789"
CHARS_NUM = DIGITS
CHARS_TIME = DIGITS + ":"
CHARS_SMALL = DIGITS + ".:-/ " + "ABCDEFGHIJKLMNOPQRSTUVWXYZ" + "ĄĆĘŁŃÓŚŹŻ"

FONTS = [
    ("Sport",   "Num",   "Barlow-Regular.ttf",          28, CHARS_NUM),
    ("Sport",   "Time",  "Barlow-SemiBold.ttf",         54, CHARS_TIME),
    ("Sport",   "Small", "Barlow-Regular.ttf",          25, CHARS_SMALL),
    ("Narrow",  "Num",   "BarlowCondensed-Regular.ttf", 31, CHARS_NUM),
    ("Narrow",  "Time",  "BarlowCondensed-Medium.ttf",  68, CHARS_TIME),
    ("Narrow",  "Small", "BarlowCondensed-Regular.ttf", 28, CHARS_SMALL),
    ("Elegant", "Num",   "Barlow-Light.ttf",            28, CHARS_NUM),
    ("Elegant", "Time",  "Barlow-Light.ttf",            56, CHARS_TIME),
    ("Elegant", "Small", "Barlow-Regular.ttf",          24, CHARS_SMALL),
]

RESOLUTIONS = {
    390: ROOT / "resources" / "fonts",
    360: ROOT / "resources-round-360x360" / "fonts",
    416: ROOT / "resources-round-416x416" / "fonts",
    454: ROOT / "resources-round-454x454" / "fonts",
    466: ROOT / "resources-round-466x466" / "fonts",
}

PAD = 2
ATLAS_W = 512


def make(out, style, kind, file, size, chars):
    font = ImageFont.truetype(str(SRC / file), size)

    glyphs = []
    for ch in chars:
        l, t, r, b = font.getbbox(ch, anchor="ls")
        adv = round(font.getlength(ch))
        glyphs.append((ch, l, t, r, b, adv))

    top = min(g[2] for g in glyphs if g[4] > g[2])
    bottom = max(g[4] for g in glyphs if g[4] > g[2])
    line_h = bottom - top
    base = -top

    x = y = PAD
    row_h = 0
    places = []
    for ch, l, t, r, b, adv in glyphs:
        w, h = max(r - l, 0), max(b - t, 0)
        if x + w + PAD > ATLAS_W:
            x = PAD
            y += row_h + PAD
            row_h = 0
        places.append((x, y, w, h))
        x += w + PAD
        row_h = max(row_h, h)
    atlas_h = y + row_h + PAD

    img = Image.new("RGBA", (ATLAS_W, atlas_h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    lines = []
    for (ch, l, t, r, b, adv), (px, py, w, h) in zip(glyphs, places):
        if w and h:
            draw.text((px - l, py - t), ch, font=font, fill=(255, 255, 255, 255), anchor="ls")
        lines.append(
            f"char id={ord(ch)} x={px} y={py} width={w} height={h} "
            f"xoffset={l} yoffset={t - top} xadvance={adv} page=0 chnl=15"
        )

    name = f"{style.lower()}_{kind.lower()}"
    img.save(out / f"{name}.png")
    header = [
        f'info face="{style}{kind}" size={size} bold=0 italic=0 charset="" unicode=1 '
        f"stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1",
        f"common lineHeight={line_h} base={base} scaleW={ATLAS_W} scaleH={atlas_h} pages=1 packed=0",
        f'page id=0 file="{name}.png"',
        f"chars count={len(lines)}",
    ]
    (out / f"{name}.fnt").write_text("\n".join(header + lines) + "\n", encoding="utf-8")
    return f'    <font id="{style}{kind}" filename="{name}.fnt" antialias="true"/>'


def main():
    for res, out in RESOLUTIONS.items():
        out.mkdir(parents=True, exist_ok=True)
        for old in out.glob("*"):
            old.unlink()
        scale = res / 390
        entries = [
            make(out, style, kind, file, round(size * scale), chars)
            for style, kind, file, size, chars in FONTS
        ]
        (out / "fonts.xml").write_text("<fonts>\n" + "\n".join(entries) + "\n</fonts>\n", encoding="utf-8")
        print(f"{res}x{res}: {len(entries)} -> {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
