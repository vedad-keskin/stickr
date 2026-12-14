from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps, ImageEnhance

OUT = Path(__file__).parent
canvas = ImageOps.fit(Image.open(OUT / 'quidditch-moonlit-background.png').convert('RGBA'), (1000, 1250))

def place(name, x, floor, height):
    image = Image.open(OUT / f'sources/{name}.png').convert('RGBA')
    alpha = image.getchannel('A').point(lambda a: 0 if a < 110 else min(255, (a - 110) * 2))
    if name in ('draco', 'ron'):
        ImageDraw.Draw(alpha).rectangle((0, 210, 112, 328), fill=0)
    image.putalpha(alpha)
    image = image.crop(alpha.getbbox())
    image = image.resize((round(image.width * height / image.height), height), Image.Resampling.LANCZOS)
    alpha = image.getchannel('A')
    image = ImageEnhance.Color(image).enhance(0.92)
    image = ImageEnhance.Brightness(image).enhance(0.96)
    image.putalpha(alpha)
    light = Image.new('RGBA', image.size, '#ffc76b')
    light.putalpha(Image.eval(alpha, lambda a: round(a * 0.055)))
    image = Image.alpha_composite(image, light)
    for blur, opacity, spread in [(17, 125, 32), (4, 170, 9)]:
        shadow = Image.new('RGBA', canvas.size)
        ImageDraw.Draw(shadow).ellipse((x + image.width * .13, floor - spread / 2, x + image.width * .92, floor + spread), fill=(0, 0, 0, opacity))
        canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(blur)))
    canvas.alpha_composite(image, (x, floor - height))

place('draco', 218, 1010, 460)
place('ron', 682, 1040, 450)
place('egg', 36, 1190, 470)
place('harry', 374, 1200, 575)

draw = ImageDraw.Draw(canvas)
for text, y, size in [('HARRY POTTER', 65, 91), ('QUIDDITCH', 180, 47)]:
    font = ImageFont.truetype('C:/Windows/Fonts/georgiab.ttf', size)
    x = (1000 - draw.textlength(text, font=font)) / 2
    draw.text((x + 2, y + 4), text, font=font, fill='#603b16', stroke_width=2, stroke_fill='#22180e')
    draw.text((x, y), text, font=font, fill='#f5d582', stroke_width=1, stroke_fill='#9b702b')

result = OUT / 'harrypotter-quidditch-moonlit-composed-v2.png'
canvas.convert('RGB').save(result)
assert Image.open(result).size == (1000, 1250)
assert Image.open(OUT / 'sources/egg.png').size == (480, 480)
print(result)
