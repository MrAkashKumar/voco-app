"""Run after building both Android editions with --split-per-abi."""
import json
import os
from pathlib import Path
import subprocess
import zipfile

sdk = Path(os.environ['ANDROID_HOME']) / 'build-tools' / '36.0.0'
root = Path(__file__).resolve().parents[1]
assets = 'assets/flutter_assets/assets/'
for edition in ('preview', 'store'):
    folder = 'preview' if edition == 'preview' else 'voice'
    expected = 'app.voco.voco.preview' if edition == 'preview' else 'app.voco.voco'
    for abi in ('arm64-v8a', 'armeabi-v7a', 'x86_64'):
        apk = root / 'build/app/outputs/flutter-apk' / f'app-{abi}-{edition}-release.apk'
        subprocess.run([sdk/'apksigner', 'verify', apk], check=True)
        manifest = subprocess.check_output([sdk/'aapt', 'dump', 'badging', apk], text=True)
        assert f"package: name='{expected}'" in manifest
        assert 'android.permission.INTERNET' not in manifest
        assert 'android.permission.ACCESS_NETWORK_STATE' not in manifest
        assert "uses-feature-not-required: name='android.hardware.microphone'" in manifest
        with zipfile.ZipFile(apk) as archive:
            prefix = assets + folder + '/'
            index = json.loads(archive.read(prefix+'index.json'))
            names = {name for name in archive.namelist() if name.startswith(assets)}
            required = {prefix + filename for filename in index.values()}
            assert names == required | {prefix+'index.json',assets+'listener.png',assets+'welcome.jpg',assets+'scenes.png'}
            assert index == json.loads((root/'assets'/folder/'index.json').read_text())
            assert archive.testzip() is None
            print(f'{edition} {abi} {apk.stat().st_size/1e6:.1f} MB, {len(required)} samples')
