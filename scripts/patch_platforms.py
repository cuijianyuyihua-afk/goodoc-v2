"""Local development settings only. Never publish with real patient data."""
import plistlib
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
android = ROOT / 'android/app/src/main/AndroidManifest.xml'
if android.exists():
    s = android.read_text()
    if 'android.permission.INTERNET' not in s:
        s = s.replace('<application', '<uses-permission android:name="android.permission.INTERNET" />\n    <application', 1)
    if 'android:usesCleartextTraffic=' not in s:
        s = s.replace('<application', '<application android:usesCleartextTraffic="true"', 1)
    android.write_text(s)
def strip_misplaced_ats(value):
    if isinstance(value, dict):
        value.pop('NSAppTransportSecurity', None)
        for v in value.values(): strip_misplaced_ats(v)
    elif isinstance(value, list):
        for v in value: strip_misplaced_ats(v)
for platform in ('ios', 'macos'):
    p = ROOT / platform / 'Runner/Info.plist'
    if p.exists():
        data = plistlib.loads(p.read_bytes())
        strip_misplaced_ats(data)
        # Classroom-only LAN IP HTTP, including older iOS versions.
        data['NSAppTransportSecurity'] = {'NSAllowsLocalNetworking': True, 'NSAllowsArbitraryLoads': True}
        if platform == 'ios':
            data['NSLocalNetworkUsageDescription'] = '수업용 가상 데이터 서버에 연결합니다.'
        p.write_bytes(plistlib.dumps(data, sort_keys=False))
for name in ('DebugProfile.entitlements','Release.entitlements'):
    p = ROOT / 'macos/Runner' / name
    if p.exists():
        data = plistlib.loads(p.read_bytes())
        data['com.apple.security.network.client'] = True
        p.write_bytes(plistlib.dumps(data, sort_keys=False))
