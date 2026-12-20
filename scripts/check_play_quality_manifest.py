#!/usr/bin/env python3
"""
Static analysis for Google Play Data safety / Core App Quality invariants
on the Deutsch بالعربي Android manifest and related XML.
Run from repo root or pass paths.
"""
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

def check_manifest(path: Path) -> list[str]:
    issues = []
    tree = ET.parse(path)
    root = tree.getroot()
    ns = {'android': 'http://schemas.android.com/apk/res/android',
          'tools': 'http://schemas.android.com/tools'}

    removed = set()
    present = set()
    for perm in root.findall('uses-permission', ns):
        name = perm.get('{http://schemas.android.com/apk/res/android}name')
        node = perm.get('{http://schemas.android.com/tools}node')
        if node == 'remove':
            removed.add(name)
        else:
            present.add(name)

    required_removed = {
        'android.permission.INTERNET',
        'android.permission.ACCESS_NETWORK_STATE',
        'android.permission.WRITE_EXTERNAL_STORAGE',
        'android.permission.READ_EXTERNAL_STORAGE',
        'android.permission.MANAGE_EXTERNAL_STORAGE',
    }
    for r in required_removed:
        if r not in removed:
            issues.append(f"Missing tools:node=remove for {r}")

    if 'android.permission.RECORD_AUDIO' not in present:
        issues.append("RECORD_AUDIO should be present (optional runtime)")

    app = root.find('application', ns)
    if app is None:
        issues.append("No <application> tag")
        return issues

    attrs = {k.split('}')[-1]: v for k, v in app.attrib.items()}
    if attrs.get('allowBackup') != 'false':
        issues.append("allowBackup must be false")
    if attrs.get('usesCleartextTraffic') != 'false':
        issues.append("usesCleartextTraffic must be false")
    if 'dataExtractionRules' not in attrs:
        issues.append("dataExtractionRules must be set")
    if 'networkSecurityConfig' not in attrs:
        issues.append("networkSecurityConfig must be set")
    if attrs.get('enableOnBackInvokedCallback') != 'true':
        issues.append("enableOnBackInvokedCallback should be true")
    if attrs.get('supportsRtl') != 'true':
        issues.append("supportsRtl should be true")

    return issues

def check_extraction_rules(path: Path) -> list[str]:
    issues = []
    tree = ET.parse(path)
    root = tree.getroot()
    for section in ('cloud-backup', 'device-transfer'):
        sec = root.find(section)
        if sec is None:
            issues.append(f"Missing {section}")
            continue
        excludes = sec.findall('exclude')
        domains = {e.get('domain') for e in excludes}
        for d in ('root', 'file', 'database', 'sharedpref', 'external'):
            if d not in domains:
                issues.append(f"{section} missing exclude for domain={d}")
    return issues

def main():
    repo = Path(sys.argv[1] if len(sys.argv) > 1 else '.')
    manifest = repo / 'android/app/src/main/AndroidManifest.xml'
    rules = repo / 'android/app/src/main/res/xml/data_extraction_rules.xml'
    issues = []
    if manifest.exists():
        issues.extend(check_manifest(manifest))
    else:
        issues.append(f"Manifest not found: {manifest}")
    if rules.exists():
        issues.extend(check_extraction_rules(rules))
    else:
        issues.append(f"Extraction rules not found: {rules}")

    if issues:
        print("SECURITY / PLAY QUALITY ISSUES FOUND:")
        for i in issues:
            print(f"  - {i}")
        sys.exit(1)
    else:
        print("All static Play quality / data-safety checks PASSED.")
        print("- INTERNET and storage permissions removed")
        print("- allowBackup=false, cleartext disabled")
        print("- dataExtractionRules fully exclude all domains")
        print("- RTL, predictive back, networkSecurityConfig present")
        sys.exit(0)

if __name__ == '__main__':
    main()
