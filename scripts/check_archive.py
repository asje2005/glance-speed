"""Check a GlanceSpeed archive is ready for an iPhone 8 on iOS 16."""
import plistlib
import subprocess
import sys
from pathlib import Path

app = Path(sys.argv[1]) / "Products/Applications/GlanceSpeed.app"
assert app.is_dir(), f"Missing app: {app}"
with (app / "Info.plist").open("rb") as stream:
    info = plistlib.load(stream)

assert info["CFBundleIdentifier"] == "com.asje2005.glancespeed", info["CFBundleIdentifier"]
assert info["MinimumOSVersion"] == "16.0", f"Needs iOS 16.0 for the iPhone 8, got {info['MinimumOSVersion']}"
assert info.get("NSLocationWhenInUseUsageDescription"), "Missing location permission text"
assert (app / "Assets.car").is_file(), "Missing compiled app icon"
assert (app / "PrivacyInfo.xcprivacy").is_file(), "Missing privacy manifest"
orientations = info.get("UISupportedInterfaceOrientations") or info.get("UISupportedInterfaceOrientations~iphone")
assert orientations and all("Landscape" in o for o in orientations), orientations
arches = subprocess.check_output(["lipo", "-archs", str(app / info["CFBundleExecutable"])], text=True).split()
assert "arm64" in arches, arches
print(f"OK: {info['CFBundleIdentifier']} {info['CFBundleShortVersionString']} ({info['CFBundleVersion']}), "
      f"iOS {info['MinimumOSVersion']}+, landscape, {arches}")
