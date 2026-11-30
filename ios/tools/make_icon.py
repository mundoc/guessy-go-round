"""Draws the 1024x1024 App Store icon: a four-colour arrow ring (the
"go-round") around a big question mark, in the game's palette.
Run:  python3 ios/tools/make_icon.py   (needs Pillow)"""
import math, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

S = 2048                      # draw at 2x, downsample for smooth edges
BG = (14, 14, 26)
COLORS = [(233, 69, 96), (67, 97, 238), (247, 127, 0), (6, 214, 160)]  # red, blue, orange, green
OUT = os.path.join(os.path.dirname(__file__), '..', 'GuessyGoRound', 'Assets.xcassets', 'AppIcon.appiconset', 'AppIcon-1024.png')

img = Image.new('RGB', (S, S), BG)

# soft radial glow behind everything
glow = Image.new('L', (S, S), 0)
ImageDraw.Draw(glow).ellipse([S*0.18, S*0.18, S*0.82, S*0.82], fill=120)
glow = glow.filter(ImageFilter.GaussianBlur(S * 0.12))
img = Image.composite(Image.new('RGB', (S, S), (46, 40, 90)), img, glow)

d = ImageDraw.Draw(img)
cx = cy = S / 2
R, W = S * 0.33, S * 0.08      # ring radius (centre of stroke) and stroke width
gap = 30                          # degrees of empty space before each arrowhead

for i, col in enumerate(COLORS):
    start = -90 + i * 90 + 4
    end = start + 90 - gap
    box = [cx - R - W/2, cy - R - W/2, cx + R + W/2, cy + R + W/2]
    d.arc(box, start, end, fill=col, width=int(W))
    # rounded tail
    a = math.radians(start)
    tx, ty = cx + R * math.cos(a), cy + R * math.sin(a)
    d.ellipse([tx - W/2, ty - W/2, tx + W/2, ty + W/2], fill=col)
    # arrowhead pointing clockwise
    a = math.radians(end)
    hx, hy = cx + R * math.cos(a), cy + R * math.sin(a)
    tang = (-math.sin(a), math.cos(a))           # clockwise direction
    norm = (math.cos(a), math.sin(a))
    L, H = W * 1.1, W * 1.0
    tip = (hx + tang[0] * L, hy + tang[1] * L)
    p1 = (hx + norm[0] * H, hy + norm[1] * H)
    p2 = (hx - norm[0] * H, hy - norm[1] * H)
    d.polygon([tip, p1, p2], fill=col)

font = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf', int(S * 0.50))
text = '?'
l, t, r, b = d.textbbox((0, 0), text, font=font)
x, y = cx - (l + r) / 2, cy - (t + b) / 2
shadow = Image.new('L', (S, S), 0)
ImageDraw.Draw(shadow).text((x, y + S * 0.012), text, font=font, fill=160)
shadow = shadow.filter(ImageFilter.GaussianBlur(S * 0.012))
img = Image.composite(Image.new('RGB', (S, S), (0, 0, 0)), img, shadow)
ImageDraw.Draw(img).text((x, y), text, font=font, fill=(240, 240, 248))

img = img.resize((1024, 1024), Image.LANCZOS)
os.makedirs(os.path.dirname(OUT), exist_ok=True)
img.save(OUT, 'PNG')   # RGB, no alpha — App Store requires an opaque icon
print('wrote', os.path.abspath(OUT))
