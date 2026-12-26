"""Check both Android editions. Pass --universal for the combined APKs."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import zipfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--universal', action='store_true')
args = parser.parse_args()
abis = ('arm64-v8a', 'armeabi-v7a', 'x86_64')
sdk = Path(os.environ['ANDROID_HOME']) / 'build-tools' / '36.0.0'
root = Path(__file__).resolve().parents[1]
assets = 'assets/flutter_assets/assets/'
for edition in ('preview', 'store'):
    folder = 'preview' if edition == 'preview' else 'voice'
    expected = 'app.voco.voco.preview' if edition == 'preview' else 'app.voco.voco'
    for abi in (('universal',) if args.universal else abis):
        suffix = edition if args.universal else f'{abi}-{edition}'
        apk = root / 'build/app/outputs/flutter-apk' / f'app-{suffix}-release.apk'
        subprocess.run([sdk/'apksigner', 'verify', apk], check=True)
        manifest = subprocess.check_output([sdk/'aapt', 'dump', 'badging', apk], text=True)
        assert f"package: name='{expected}'" in manifest
        assert 'android.permission.INTERNET' not in manifest
        assert 'android.permission.ACCESS_NETWORK_STATE' not in manifest
        assert "uses-feature-not-required: name='android.hardware.microphone'" in manifest
        assert "sdkVersion:'24'" in manifest
        assert "supports-screens: 'small' 'normal' 'large' 'xlarge'" in manifest
        targets = abis if args.universal else (abi,)
        with zipfile.ZipFile(apk) as archive:
            for target in targets:
                for lib in ('libflutter.so', 'libapp.so'):
                    assert archive.getinfo(f'lib/{target}/{lib}').file_size > 0
            prefix = assets + folder + '/'
            index = json.loads(archive.read(prefix+'index.json'))
            names = {name for name in archive.namelist() if name.startswith(assets)}
            required = {prefix + filename for filename in index.values()}
            assert names == required | {prefix+'index.json',assets+'listener.png',assets+'welcome.jpg',assets+'scenes.png',assets+'portraits.png'}
            assert index == json.loads((root/'assets'/folder/'index.json').read_text())
            assert archive.testzip() is None
            print(f'{edition} {abi} {apk.stat().st_size/1e6:.1f} MB, {len(required)} samples')
