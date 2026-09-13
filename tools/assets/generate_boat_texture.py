"""Deterministic painted fiberglass wear; original generated asset, no downloads."""
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw

rng = Random(7319)
image = Image.new('RGB', (256, 256), (194, 186, 168))
draw = ImageDraw.Draw(image)
for y in range(256):
    for x in range(256):
        v = rng.randrange(164, 220)
        image.putpixel((x, y), (v, max(0,v-10), max(0,v-22)))
for _ in range(380):
    x, y = rng.randrange(256), rng.randrange(256)
    length = rng.randrange(2, 19)
    draw.line((x,y,x+length,y+rng.randrange(-1,2)), fill=(rng.randrange(55,120),105,94))
for _ in range(90):
    x, y = rng.randrange(256), rng.randrange(256)
    draw.rectangle((x,y,x+rng.randrange(1,4),y+rng.randrange(2,8)),fill=(100,91,77))
target = Path(__file__).resolve().parents[2]/'assets/textures/environment/boat_wear.png'
image.save(target)
print(target)
