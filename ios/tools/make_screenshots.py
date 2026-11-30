"""Turns raw simulator screenshots (ios/AppStore/screenshots/*.png, 2868x1320)
into captioned App Store screenshots at the same 6.9" landscape size.
Run:  python3 ios/tools/make_screenshots.py"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', 'AppStore', 'screenshots')
OUT = os.path.join(HERE, '..', 'AppStore', 'screenshots-captioned')
W, H = 2868, 1320
SHOTS = [
    ('2-word',            'Describe the word.', 'Pass the phone before the secret timer goes off!'),
    ('4-popular-opinion', 'Popular Opinion',    'A second game: guess the most popular answers'),
    ('3-frenzy',          'Frenzy Mode',        'Wild rule cards twist every round'),
    ('5-scores',          'Two teams, one phone', 'Built for parties, road trips and family nights'),
    ('6-winner',          'First to the goal wins', 'English & German word lists'),
]
bold = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf', 104)
reg = ImageFont.truetype('/System/Library/Fonts/Avenir Next.ttc', 58, index=5)  # Avenir Next Medium

os.makedirs(OUT, exist_ok=True)
for i, (name, title, sub) in enumerate(SHOTS, 1):
    bg = Image.new('RGB', (W, H), (14, 14, 26))
    glow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(glow).ellipse([W*0.2, -H*0.4, W*0.8, H*0.6], fill=150)
    bg = Image.composite(Image.new('RGB', (W, H), (60, 30, 110)), bg, glow.filter(ImageFilter.GaussianBlur(260)))
    d = ImageDraw.Draw(bg)
    d.text((W/2, 130), title, font=bold, fill=(247, 127, 0) if i % 2 else (233, 69, 96), anchor='mm')
    d.text((W/2, 240), sub, font=reg, fill=(240, 240, 248), anchor='mm')

    shot = Image.open(os.path.join(SRC, name + '.png')).convert('RGB')
    sw = int(W * 0.70); sh = int(shot.height * sw / shot.width)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    x, y = (W - sw) // 2, 320
    r = 60
    mask = Image.new('L', (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw, sh], r, fill=255)
    shadow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle([x, y + 20, x + sw, y + sh + 20], r, fill=200)
    bg = Image.composite(Image.new('RGB', (W, H), (0, 0, 0)), bg, shadow.filter(ImageFilter.GaussianBlur(40)))
    d = ImageDraw.Draw(bg)
    d.rounded_rectangle([x - 14, y - 14, x + sw + 14, y + sh + 14], r + 14, fill=(42, 42, 69))  # device-ish bezel
    bg.paste(shot, (x, y), mask)
    out = f'{i}-{name.split("-", 1)[1]}.png'   # e.g. 1-word.png
    bg.save(os.path.join(OUT, out))
    print('wrote', out)
