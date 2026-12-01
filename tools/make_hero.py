# creator: dawid halamoda
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os
B = os.path.join(os.path.dirname(__file__), "..")
W, H = 1440, 720
img = Image.new("RGB", (W, H))
px = img.load()
for y in range(H):
    for x in range(W):
        t = x / W
        d = ((x - 1000) ** 2 + (y - 360) ** 2) ** 0.5
        g = max(0, 1 - d / 900)
        px[x, y] = (int(10 + 14 * g), int(12 + 18 * g), int(18 + 34 * g))

def watch(path, d):
    face = Image.open(path).convert("RGB").resize((d, d), Image.LANCZOS)
    bz = int(d * 0.07)
    D = d + 2 * bz
    w = Image.new("RGBA", (D, D), (0, 0, 0, 0))
    dr = ImageDraw.Draw(w)
    dr.ellipse((0, 0, D - 1, D - 1), fill=(48, 50, 56, 255))
    dr.ellipse((3, 3, D - 4, D - 4), fill=(30, 31, 35, 255))
    dr.ellipse((bz - 4, bz - 4, bz + d + 3, bz + d + 3), fill=(0, 0, 0, 255))
    m = Image.new("L", (d, d), 0)
    ImageDraw.Draw(m).ellipse((0, 0, d - 1, d - 1), fill=255)
    w.paste(face, (bz, bz), m)
    return w

def put(w, cx, cy):
    sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    D = w.size[0]
    ImageDraw.Draw(sh).ellipse((cx - D // 2, cy - D // 2 + 18, cx + D // 2, cy + D // 2 + 18), fill=(0, 0, 0, 170))
    sh = sh.filter(ImageFilter.GaussianBlur(22))
    img.paste(sh, (0, 0), sh)
    img.paste(w, (cx - D // 2, cy - D // 2), w)

S = os.path.join(B, "screenshots")
put(watch(os.path.join(S, "02_sport_zielony_czerwony.png"), 330), 780, 380)
put(watch(os.path.join(S, "03_elegancka_niebieski_pomaranczowy.png"), 330), 1220, 380)
put(watch(os.path.join(S, "01_waska_pomaranczowy_niebieski.png"), 460), 1000, 360)

F = os.path.join(B, "fonts_src")
dr = ImageDraw.Draw(img)
t1 = ImageFont.truetype(os.path.join(F, "BarlowCondensed-Medium.ttf"), 84)
t2 = ImageFont.truetype(os.path.join(F, "Barlow-Light.ttf"), 34)
t3 = ImageFont.truetype(os.path.join(F, "Barlow-Regular.ttf"), 26)
x = 80
dr.text((x, 200), "SIMPLER", font=t1, fill=(255, 255, 255))
dr.text((x, 285), "HYBRID RINGS", font=t1, fill=(255, 140, 26))
dr.rectangle((x, 392, x + 70, 396), fill=(30, 144, 255))
dr.text((x, 420), "Analog + digital watch face", font=t2, fill=(220, 222, 228))
dr.text((x, 480), "Heart rate  ·  Steps  ·  Date", font=t3, fill=(150, 154, 164))
dr.text((x, 518), "4 fonts  ·  6 colors  ·  Always-on", font=t3, fill=(150, 154, 164))
img.save(os.path.join(B, "store", "hero_1440x720.png"))
