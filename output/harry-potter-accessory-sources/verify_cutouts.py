"""Check source pixels, transparent backgrounds, and removal of display pencils."""
import json
from pathlib import Path
from PIL import Image

folder = Path(__file__).resolve().parent
workspace = folder.parents[1]
checks = {
    'VD393': {'solid': [(170, 120)], 'clear': [(200, 10), (200, 240)]},
    'VD396': {'solid': [(120, 236), (250, 300)], 'clear': [(160, 250)]},
    'VD439': {'solid': [(110, 75)], 'clear': [(6, 10)]},
    'VD440': {'solid': [(278, 352), (270, 275)], 'clear': [(300, 480)]},
}
for item in json.loads((folder/'sources.json').read_text()):
    code = item['id']
    source = Image.open(workspace/item['sourceFile']).convert('RGB')
    cutout = Image.open(workspace/item['cutoutFile']).convert('RGBA')
    assert cutout.size == source.size, code
    assert cutout.convert('RGB').tobytes() == source.tobytes(), code
    alpha = cutout.getchannel('A')
    assert alpha.getextrema() == (0, 255), code
    assert all(alpha.getpixel(p) >= 230 for p in checks[code]['solid']), code
    assert all(alpha.getpixel(p) == 0 for p in checks[code]['clear']), code
    asset = Image.open(workspace/item['assetFile'])
    assert asset.size == (320, 320), code
    assert asset.getchannel('A').getextrema() == (0, 255), code
print('All four accessory cutouts preserve source pixels and pass transparency and detail checks.')
