#!/usr/bin/env python3
import math
import os
import zipfile
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H = 720, 1280
FRAMES = 36
FPS = 12
BG = (8, 10, 14)
TEAL = (0, 224, 196)
WHITE = (238, 246, 246)
FONT_BOLD = "/mnt/c/Windows/Fonts/seguisb.ttf"
FONT_REG = "/mnt/c/Windows/Fonts/seguisbi.ttf"
ROOT = "/mnt/c/Users/nickc/OneDrive/Desktop/TERVAXON/assets"


def ease(x):
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)


def alpha_color(rgb, a):
    return (rgb[0], rgb[1], rgb[2], int(255 * max(0.0, min(1.0, a))))


def draw_frame(i):
    t = i / (FRAMES - 1)
    fade = ease(i / 8.0)
    pulse = 0.85 + 0.15 * math.sin(t * math.pi * 2)

    img = Image.new("RGB", (W, H), BG)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)

    cx, cy, r = W // 2, 500, 128
    ring_w = 12
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((cx - r, cy - r, cx + r, cy + r), outline=alpha_color(TEAL, 0.55 * fade * pulse), width=26)
    glow = glow.filter(ImageFilter.GaussianBlur(18))
    img = Image.alpha_composite(img.convert("RGBA"), glow)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)

    d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=alpha_color(TEAL, fade), width=ring_w)
    t_bar = 20
    d.rounded_rectangle((cx - 62, cy - 62, cx + 62, cy - 62 + t_bar), radius=6, fill=alpha_color(WHITE, fade))
    d.rounded_rectangle((cx - t_bar // 2, cy - 62, cx + t_bar // 2, cy + 78), radius=6, fill=alpha_color(WHITE, fade))

    font_logo = ImageFont.truetype(FONT_BOLD, 66)
    word = "TERVAXON"
    spacing = 8
    widths = [d.textlength(ch, font=font_logo) for ch in word]
    total = sum(widths) + spacing * (len(word) - 1)
    x = (W - total) / 2
    for ch, w in zip(word, widths):
        d.text((x, 730), ch, font=font_logo, fill=alpha_color(WHITE, fade))
        x += w + spacing

    font_sub = ImageFont.truetype(FONT_REG, 24)
    sub = "A N D R O I D   1 5"
    sw = d.textlength(sub, font=font_sub)
    d.text(((W - sw) / 2, 820), sub, font=font_sub, fill=alpha_color(TEAL, fade * 0.9))

    bx0, bx1, by = 180, 540, 1070
    d.rounded_rectangle((bx0, by, bx1, by + 8), radius=4, fill=(40, 48, 52, int(255 * fade)))
    prog = ease(t)
    ex = int(bx0 + (bx1 - bx0) * prog)
    if ex > bx0:
        bar_glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bgd = ImageDraw.Draw(bar_glow)
        bgd.rounded_rectangle((bx0, by, ex, by + 8), radius=4, fill=alpha_color(TEAL, 0.8 * fade))
        bar_glow = bar_glow.filter(ImageFilter.GaussianBlur(10))
        img = Image.alpha_composite(img, bar_glow)
        d.rounded_rectangle((bx0, by, ex, by + 8), radius=4, fill=alpha_color(TEAL, fade))
        d.ellipse((ex - 7, by - 3, ex + 7, by + 11), fill=alpha_color(WHITE, fade))

    img = Image.alpha_composite(img, layer)
    return img.convert("RGB")


def main():
    src = os.path.join(ROOT, "bootanimation")
    part = os.path.join(src, "part0")
    os.makedirs(part, exist_ok=True)
    for f in os.listdir(part):
        os.remove(os.path.join(part, f))
    for i in range(FRAMES):
        draw_frame(i).save(os.path.join(part, "%02d.png" % i), optimize=True)
    desc = "%d %d %d\np 1 10 part0\n" % (W, H, FPS)
    with open(os.path.join(src, "desc.txt"), "w", newline="\n") as f:
        f.write(desc)
    out = os.path.join(ROOT, "bootanimation.zip")
    with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_STORED) as z:
        z.writestr("desc.txt", desc)
        for i in range(FRAMES):
            z.write(os.path.join(part, "%02d.png" % i), "part0/%02d.png" % i)
    print("GERADO:", out, os.path.getsize(out), "bytes,", FRAMES, "frames @", FPS, "fps")


if __name__ == "__main__":
    main()
