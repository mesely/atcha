#!/usr/bin/env python3
"""Build a signed LAN review APK using the existing release identity.

The host-scoped HTTP overlay is removed in finally. Production configuration
is untouched. Only the isolated stack's public anonymous key enters the APK.
"""
import argparse
import ipaddress
import json
import pathlib
import shutil
import subprocess
import tempfile

parser = argparse.ArgumentParser()
parser.add_argument('--host', required=True)
parser.add_argument('--build', type=int, default=9)
parser.add_argument('--flutter', default='/Users/selmanyilmaz/development/flutter/bin/flutter')
parser.add_argument('--out', required=True)
args = parser.parse_args()
host = ipaddress.ip_address(args.host)
if not host.is_private or host.is_loopback:
    raise SystemExit('A private LAN address is required.')
root = pathlib.Path(__file__).resolve().parents[2]
target = pathlib.Path(args.out)
if target.exists():
    raise SystemExit('Choose a new artifact name; existing APKs are preserved.')
env = dict(line.split('=', 1) for line in (root / 'tool/.stack/docker/env').read_text().splitlines() if '=' in line)
if env['SUPABASE_URL'] != 'http://127.0.0.1:55321':
    raise SystemExit('Expected isolated verification stack.')
if not (root / 'android/key.properties').exists():
    raise SystemExit('Existing release signing is required.')
config = {
    'SUPABASE_URL': f'http://{host}:55321',
    'SUPABASE_ANON_KEY': env['SUPABASE_ANON_KEY'],
    'PUSH_ENABLED': 'false',
}
overlay = root / 'android/app/src/release'
manifest = overlay / 'AndroidManifest.xml'
policy = overlay / 'res/xml/review_network_security.xml'
if manifest.exists() or policy.exists():
    raise SystemExit('Existing release overlay would be overwritten.')
try:
    policy.parent.mkdir(parents=True, exist_ok=True)
    policy.write_text(
        '<network-security-config><base-config cleartextTrafficPermitted="false"/>'
        '<domain-config cleartextTrafficPermitted="true"><domain includeSubdomains="false">'
        f'{host}</domain></domain-config></network-security-config>'
    )
    manifest.write_text(
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android">'
        '<application android:networkSecurityConfig="@xml/review_network_security"/></manifest>'
    )
    with tempfile.TemporaryDirectory(dir=root / 'tool/.stack') as temp:
        defines = pathlib.Path(temp) / 'defines.json'
        defines.write_text(json.dumps(config))
        subprocess.run([
            args.flutter, 'build', 'apk', '--release', '--build-name=1.0.3',
            f'--build-number={args.build}', f'--dart-define-from-file={defines}',
        ], cwd=root, check=True)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(root / 'build/app/outputs/flutter-apk/app-release.apk', target)
        print(f'Review artifact: {target}')
finally:
    manifest.unlink(missing_ok=True)
    policy.unlink(missing_ok=True)
    for directory in [policy.parent, policy.parent.parent, overlay]:
        try:
            directory.rmdir()
        except OSError:
            pass
