"""Check the actual release bundle and listing. Requires Java and official bundletool."""
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[1]
BUNDLE = ROOT / 'build/app/outputs/bundle/release/app-release.aab'
TOOL = ROOT / 'build/bundletool-all-1.18.3.jar'
ANDROID = '{http://schemas.android.com/apk/res/android}'


def command(*args):
    result = subprocess.run(args, cwd=ROOT, text=True, capture_output=True, encoding='utf-8', errors='replace')
    assert result.returncode == 0, result.stderr[-2000:] or result.stdout[-2000:]
    return result.stdout


def main():
    assert BUNDLE.is_file() and TOOL.is_file(), 'Build the release AAB and download official bundletool first.'
    command('java', '-jar', str(TOOL), 'validate', f'--bundle={BUNDLE}')
    manifest = ET.fromstring(command('java', '-jar', str(TOOL), 'dump', 'manifest', f'--bundle={BUNDLE}', '--module=base'))
    assert manifest.attrib['package'] == 'app.stickr'
    assert int(manifest.find('uses-sdk').attrib[ANDROID + 'targetSdkVersion']) >= 36
    assert manifest.find('application').attrib.get(ANDROID + 'debuggable', 'false') == 'false'
    permissions = [node.attrib[ANDROID + 'name'] for node in manifest.findall('uses-permission')]
    assert not any(name in permissions for name in [
        'com.google.android.gms.permission.AD_ID', 'android.permission.ACCESS_FINE_LOCATION',
        'android.permission.CAMERA', 'android.permission.RECORD_AUDIO', 'android.permission.READ_CONTACTS',
    ]), permissions
    config = json.loads(command('java', '-jar', str(TOOL), 'dump', 'config', f'--bundle={BUNDLE}'))
    assert config['optimizations']['uncompressNativeLibraries']['alignment'] == 'PAGE_ALIGNMENT_16K'
    libraries = []
    with zipfile.ZipFile(BUNDLE) as bundle:
        for name in bundle.namelist():
            if not name.endswith('.so') or not any(f'/{abi}/' in name for abi in ('arm64-v8a', 'x86_64')):
                continue
            data = bundle.read(name)
            assert data[:6] == b'\x7fELF\x02\x01', f'{name}: expected ELF64 little-endian'
            offset = struct.unpack_from('<Q', data, 32)[0]
            entry_size, count = struct.unpack_from('<HH', data, 54)
            for index in range(count):
                header = offset + index * entry_size
                if struct.unpack_from('<I', data, header)[0] == 1:
                    assert struct.unpack_from('<Q', data, header + 48)[0] >= 16384, f'{name}: ELF segment alignment'
            libraries.append(name)
    assert libraries, 'No 64-bit native libraries inspected'
    signature = command('jarsigner', '-verify', str(BUNDLE))
    assert 'jar verified.' in signature and 'contains unsigned entries' not in signature
    certificate = command('keytool', '-printcert', '-jarfile', str(BUNDLE))
    assert 'SHA256: 8F:7B:91:B5:22:69:0F:33:9C:52:07:0C:1B:28:FF:CA:60:91:8A:15:78:4A:C2:30:49:1F:D3:58:22:2F:72:E8' in certificate
    assert 'CN=Android Debug' not in certificate
    listing = json.loads((ROOT / 'docs/google-play-listing.json').read_text(encoding='utf-8'))
    for language, fields in listing.items():
        for field, maximum in [('title', 30), ('shortDescription', 80), ('fullDescription', 4000), ('releaseNotes', 500)]:
            assert 0 < len(fields[field]) <= maximum, f'{language}/{field}: {len(fields[field])} characters'
    for name, size in [('stickr-play-icon.png', (512, 512)), ('stickr-play-feature.png', (1024, 500))]:
        image = (ROOT / 'design/brand' / name).read_bytes()
        assert image[:8] == b'\x89PNG\r\n\x1a\n' and struct.unpack_from('>II', image, 16) == size
    print(json.dumps({'package': manifest.attrib['package'], 'versionName': manifest.attrib[ANDROID + 'versionName'],
        'versionCode': manifest.attrib[ANDROID + 'versionCode'], 'bytes': BUNDLE.stat().st_size,
        'sha256': hashlib.sha256(BUNDLE.read_bytes()).hexdigest(), '64bitLibrariesChecked': len(libraries),
        'permissions': permissions}, indent=2))
    print('Bundle structure, upload signature, 16 KB alignment, listing limits and store-graphic sizes passed.')


if __name__ == '__main__':
    main()
