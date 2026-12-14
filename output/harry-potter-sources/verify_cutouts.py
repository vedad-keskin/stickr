"""Check source pixels, transparency, and the previously clipped face highlights."""
import json
from pathlib import Path
from PIL import Image

folder = Path(__file__).resolve().parent
workspace = folder.parents[1]
face_highlights = {
    'VD385': (691, 378),
    'VD388': (680, 376),
    'VD389': (687, 379),
    'VD425': (680, 322),
}
for item in json.loads((folder/'sources.json').read_text()):
    original = Image.open(workspace/item['originalFile']).convert('RGB')
    cutout = Image.open(workspace/item['cutoutFile']).convert('RGBA')
    alpha = cutout.getchannel('A')
    assert cutout.size == original.size == (1001, 1001), item['id']
    assert cutout.convert('RGB').tobytes() == original.tobytes(), item['id']
    assert alpha.getextrema() == (0, 255), item['id']
    assert alpha.crop((0, 820, 1001, 1001)).getbbox() is None, item['id']
    if item['id'] in face_highlights:
        # These skin-highlight pixels were fully transparent in the faulty mask.
        assert alpha.getpixel(face_highlights[item['id']]) >= 240, item['id']
    asset = Image.open(workspace/item['assetFile'])
    assert asset.size == (320, 320), item['id']
print('All five cutouts preserve the original pixels; all four face-edge checks pass.')
