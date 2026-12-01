# creator: dawid halamoda
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os
B = os.path.join(os.path.dirname(__file__), "..")
S = os.path.join(B, "screenshots", "01_waska_pomaranczowy_niebieski.png")
F = os.path.join(B, "fonts_src")

def bg(W, H, cx, cy):
    img = Image.new("RGB", (W, H))
    px = img.load()
    for y in range(H):
        for x in range(W):
            g = max(0, 1 - ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5 / (W * 0.75))
            px[x, y] = (int(10 + 14 * g), int(12 + 18 * g), int(18 + 34 * g))
    return img

def watch(d, ss=1):
    face = Image.open(S).convert("RGB").resize((d, d), Image.LANCZOS)
    bz = int(d * 0.07)
    D = d + 2 * bz
    w = Image.new("RGBA", (D, D), (0, 0, 0, 0))
    dr = ImageDraw.Draw(w)
    dr.ellipse((0, 0, D - 1, D - 1), fill=(48, 50, 56, 255))
    dr.ellipse((3 * ss, 3 * ss, D - 1 - 3 * ss, D - 1 - 3 * ss), fill=(30, 31, 35, 255))
    m = Image.new("L", (d, d), 0)
    ImageDraw.Draw(m).ellipse((0, 0, d - 1, d - 1), fill=255)
    w.paste(face, (bz, bz), m)
    return w

W = 500
img = bg(W, W, 250, 215)
w = watch(340)
D = w.size[0]
cx, cy = 250, 215
sh = Image.new("RGBA", (W, W), (0, 0, 0, 0))
ImageDraw.Draw(sh).ellipse((cx - D // 2, cy - D // 2 + 14, cx + D // 2, cy + D // 2 + 14), fill=(0, 0, 0, 170))
sh = sh.filter(ImageFilter.GaussianBlur(16))
img.paste(sh, (0, 0), sh)
img.paste(w, (cx - D // 2, cy - D // 2), w)
dr = ImageDraw.Draw(img)
f = ImageFont.truetype(os.path.join(F, "BarlowCondensed-Medium.ttf"), 44)
t1, t2 = "SIMPLER ", "HYBRID RINGS"
w1 = dr.textlength(t1, font=f); w2 = dr.textlength(t2, font=f)
x0 = (W - w1 - w2) / 2
dr.text((x0, 430), t1, font=f, fill=(255, 255, 255))
dr.text((x0 + w1, 430), t2, font=f, fill=(255, 140, 26))
img.save(os.path.join(B, "store", "cover_500x500.png"))

N = 512
w = watch(int(N / 1.14), 4)
icon = Image.new("RGBA", (N, N), (0, 0, 0, 0))
D = w.size[0]
icon.paste(w, ((N - D) // 2, (N - D) // 2), w)
icon.resize((128, 128), Image.LANCZOS).save(os.path.join(B, "store", "icon_128x128.png"))
