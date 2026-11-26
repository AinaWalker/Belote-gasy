"""Génère l'icône de l'application (Android et iOS) à partir d'un dessin
vectoriel simple : deux cartes en éventail (As de cœur, As de pique) sur un
tapis vert. Usage : python3 tool/generate_icons.py (depuis app/)."""
import math
import os

from PIL import Image, ImageDraw, ImageFilter

S = 1024  # Taille de travail.
FELT_LIGHT = (67, 160, 71)
FELT_DARK = (14, 66, 28)
GOLD = (255, 202, 40)
RED = (198, 40, 40)
BLACK = (33, 33, 33)


def felt(size):
    """Tapis vert éclairé au centre."""
    img = Image.new("RGB", (size, size))
    px = img.load()
    c = size / 2
    for y in range(size):
        for x in range(size):
            d = min(1.0, math.hypot(x - c, y - c * 0.85) / (size * 0.75))
            px[x, y] = tuple(int(a + (b - a) * d) for a, b in zip(FELT_LIGHT, FELT_DARK))
    return img.convert("RGBA")


def heart(cx, cy, r):
    pts = []
    for i in range(200):
        t = 2 * math.pi * i / 200
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((cx + x * r / 16, cy - y * r / 16))
    return pts


def card(suit, w=360, h=520):
    """Une carte : As de [suit] ('heart' ou 'spade')."""
    pad = 40
    img = Image.new("RGBA", (w + 2 * pad, h + 2 * pad), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    box = (pad, pad, pad + w, pad + h)
    d.rounded_rectangle(box, radius=42, fill=(255, 253, 247), outline=GOLD, width=12)
    cx, cy = pad + w / 2, pad + h / 2
    if suit == "heart":
        d.polygon(heart(cx, cy + 10, 120), fill=RED)
        color = RED
    else:
        # Pique : un cœur retourné et une tige.
        pts = [(x, 2 * (cy - 20) - y) for x, y in heart(cx, cy - 20, 115)]
        d.polygon(pts, fill=BLACK)
        d.polygon([(cx, cy + 20), (cx - 55, cy + 125), (cx + 55, cy + 125)], fill=BLACK)
        color = BLACK
    # Coins : un petit symbole de l'enseigne.
    for (x, y, flip) in [(pad + 52, pad + 62, False), (pad + w - 52, pad + h - 62, True)]:
        if suit == "heart":
            d.polygon(heart(x, y, 26), fill=color)
        else:
            pts = [(px, 2 * y - py) for px, py in heart(x, y - 4, 24)]
            d.polygon(pts, fill=color)
            d.polygon([(x, y + 4), (x - 12, y + 26), (x + 12, y + 26)], fill=color)
    return img


def cards_layer(size, scale):
    """Les deux cartes en éventail, avec ombre, centrées."""
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    for suit, angle, dx in [("spade", 14, -0.11), ("heart", -12, 0.11)]:
        c = card(suit)
        c = c.resize((int(c.width * scale), int(c.height * scale)), Image.LANCZOS)
        c = c.rotate(angle, resample=Image.BICUBIC, expand=True)
        x = int(size / 2 + dx * size - c.width / 2)
        y = int(size / 2 - c.height / 2)
        shadow = Image.new("RGBA", c.size, (0, 0, 0, 0))
        shadow.putalpha(c.getchannel("A").point(lambda a: int(a * 0.45)))
        shadow = shadow.filter(ImageFilter.GaussianBlur(14 * scale))
        layer.alpha_composite(shadow, (x + int(10 * scale), y + int(18 * scale)))
        layer.alpha_composite(c, (x, y))
    return layer


def full_icon():
    img = felt(S)
    # Anneau doré discret.
    ring = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(ring).ellipse((70, 70, S - 70, S - 70), outline=GOLD + (90,), width=10)
    img.alpha_composite(ring)
    img.alpha_composite(cards_layer(S, 1.15))
    return img


def save(img, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.resize((size, size), Image.LANCZOS).save(path)


def main():
    icon = full_icon()
    icon.save("assets/icon/icon.png")

    res = "android/app/src/main/res"
    densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    # Icône adaptative : premier plan dans la zone sûre (66 % des 108 dp).
    foreground = cards_layer(S, 0.78)
    for name, k in densities.items():
        save(icon, f"{res}/mipmap-{name}/ic_launcher.png", int(48 * k))
        save(foreground, f"{res}/mipmap-{name}/ic_launcher_foreground.png", int(108 * k))
        save(felt(432), f"{res}/mipmap-{name}/ic_launcher_background.png", int(108 * k))

    ios = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    rgb = icon.convert("RGB")  # iOS refuse la transparence.
    for f in os.listdir(ios):
        if f.endswith(".png"):
            px = float(f.split("-")[-1].split("x")[0])
            mult = int(f.split("@")[1][0])
            save(rgb, f"{ios}/{f}", round(px * mult))


if __name__ == "__main__":
    main()
