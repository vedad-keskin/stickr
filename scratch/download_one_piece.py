from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.request import urlopen
import re

html = Path('scratch/kinder-one-piece.html').read_text(encoding='utf-8')
urls = list(dict.fromkeys(re.findall(r'https://[^"\s]+/kinderjoy_onepiece_(?:VS\d+|banner_mob)\.webp', html)))
target = Path('scratch/one-piece-originals')
target.mkdir(exist_ok=True)

def download(url):
    path = target / url.rsplit('_', 1)[-1]
    if 'banner_mob' in url:
        path = target / 'cover.webp'
    with urlopen(url, timeout=30) as response:
        path.write_bytes(response.read())
    return f'{path.name}: {path.stat().st_size}'

with ThreadPoolExecutor(max_workers=6) as pool:
    print('\n'.join(pool.map(download, urls)))
