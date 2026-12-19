#!/usr/bin/env python3
"""
Static Google Play / Data-safety / Core App Quality checks for the
Deutsch بالعربي Android manifest and related XML resources.

Run from repo root:
  python3 scripts/play_compliance_static_check.py
"""
from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "android/app/src/main/AndroidManifest.xml"
EXTRACTION = ROOT / "android/app/src/main/res/xml/data_extraction_rules.xml"
NETWORK = ROOT / "android/app/src/main/res/xml/network_security_config.xml"

NS = {
    "android": "http://schemas.android.com/apk/res/android",
    "tools": "http://schemas.android.com/tools",
}

REQUIRED_REMOVED_PERMISSIONS = {
    "android.permission.INTERNET",
    "android.permission.ACCESS_NETWORK_STATE",
    "android.permission.ACCESS_WIFI_STATE",
    "android.permission.CHANGE_NETWORK_STATE",
    "android.permission.MANAGE_EXTERNAL_STORAGE",
    "android.permission.WRITE_EXTERNAL_STORAGE",
    "android.permission.READ_EXTERNAL_STORAGE",
    "android.permission.READ_MEDIA_IMAGES",
    "android.permission.READ_MEDIA_VIDEO",
    "android.permission.READ_MEDIA_AUDIO",
}

def fail(msg: str) -> None:
    print(f"FAIL: {msg}")
    sys.exit(1)

def check_manifest() -> None:
    if not MANIFEST.exists():
        fail(f"Missing {MANIFEST}")
    tree = ET.parse(MANIFEST)
    root = tree.getroot()

    # allowBackup must be false
    app = root.find("application")
    if app is None:
        fail("No <application> element")
    allow_backup = app.get(f"{{{NS['android']}}}allowBackup")
    if allow_backup != "false":
        fail(f'allowBackup must be "false", got {allow_backup!r}')

    cleartext = app.get(f"{{{NS['android']}}}usesCleartextTraffic")
    if cleartext != "false":
        fail(f'usesCleartextTraffic must be "false", got {cleartext!r}')

    # Removed permissions
    removed = set()
    for perm in root.findall("uses-permission"):
        name = perm.get(f"{{{NS['android']}}}name")
        node = perm.get(f"{{{NS['tools']}}}node")
        if node == "remove" and name:
            removed.add(name)

    missing = REQUIRED_REMOVED_PERMISSIONS - removed
    if missing:
        fail(f"Missing tools:node=\"remove\" for: {sorted(missing)}")

    # RECORD_AUDIO must be present (optional)
    audio = root.find(
        f"uses-permission[@{{{NS['android']}}}name='android.permission.RECORD_AUDIO']"
    )
    if audio is None:
        fail("RECORD_AUDIO permission declaration missing")

    print("Manifest checks: PASS")

def check_extraction() -> None:
    if not EXTRACTION.exists():
        fail(f"Missing {EXTRACTION}")
    tree = ET.parse(EXTRACTION)
    root = tree.getroot()
    domains = {"root", "file", "database", "sharedpref", "external"}
    for section in ("cloud-backup", "device-transfer"):
        sec = root.find(section)
        if sec is None:
            fail(f"Missing <{section}>")
        excluded = {e.get("domain") for e in sec.findall("exclude")}
        if not domains.issubset(excluded):
            fail(f"{section} does not exclude all domains: {domains - excluded}")
    print("Data extraction rules: PASS")

def check_network() -> None:
    if not NETWORK.exists():
        print("network_security_config.xml not found — skipping (optional if cleartext=false)")
        return
    tree = ET.parse(NETWORK)
    root = tree.getroot()
    # Basic sanity: base-config should cleartextTrafficPermitted=false
    base = root.find("base-config")
    if base is not None:
        permitted = base.get("cleartextTrafficPermitted")
        if permitted == "true":
            fail("network_security_config allows cleartext")
    print("Network security config: PASS")

def main() -> None:
    print("Google Play static compliance checks")
    check_manifest()
    check_extraction()
    check_network()
    print("\nAll static checks passed.")

if __name__ == "__main__":
    main()
