
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build"
TEMPLATE = ROOT.parent / "packages" / "0x000000F4-1.3.2-test.zip"

parser = argparse.ArgumentParser()
parser.add_argument("--version", required=True)
parser.add_argument("--name", default="Klocki")
args = parser.parse_args()

version = args.version
name = args.name

if not re.fullmatch(r"[0-9]\.[0-9]\.[0-9]-test", version):
    sys.exit("Expected version format: 1.3.3-test")

if not re.fullmatch(r"[\w +.-]{1,40}", name):
    sys.exit("Invalid application name")

version_code = int(version.split("-")[0].replace(".", ""))

if version_code <= 132:
    sys.exit("Version must be newer than 1.3.2-test")

package = OUT / f"0x000000F4-{version}.zip"
stage = OUT / "package_stage"

if package.exists():
    sys.exit("Package already exists")

def run(*cmd):
    subprocess.check_call(cmd, cwd=ROOT)

print("[1/6] Generating HTML and QML", flush=True)
run(sys.executable, "tools/build.py")

print("[2/6] Running tests", flush=True)
run(
    "node", "--test",
    "tests/engine.test.js",
    "tests/ui.test.js",
    "tests/port.test.js"
)

print("[3/6] Building native executable", flush=True)

native_out = OUT / "native"
if native_out.exists():
    shutil.rmtree(native_out)

run(sys.executable, "tools/build_native.py", name, version)

print("[4/6] Preparing package files", flush=True)

if stage.exists():
    shutil.rmtree(stage)

stage.mkdir(parents=True)

with zipfile.ZipFile(TEMPLATE) as z:
    manifest = z.read("ManifestFile.ini").decode("utf-16")
    store = json.loads(z.read("store.json"))

manifest = manifest.replace('"Klocki+"', f'"{name}"')
manifest = manifest.replace("v1.3.2-test", f"v{version}")

manifest, count = re.subn(
    r"(?m)^(ApplicationVersion\s*=\s*)132\s*$",
    lambda m: m.group(1) + str(version_code),
    manifest
)

if count != 1:
    sys.exit("Unexpected manifest version format")

(stage / "ManifestFile.ini").write_text(
    manifest, encoding="utf-16"
)

store["name"] = name
store["author"] = "Klocki project"
store["version"] = version
store["summary"] = (
    "Experimental game startup check; "
    "gameplay remains locked pending verified vehicle state."
)

(stage / "store.json").write_text(
    json.dumps(store, indent=2, ensure_ascii=False),
    encoding="utf-8"
)

shutil.copy2(
    native_out / "SensusBlocksDev.exe",
    stage / "SensusBlocksDev.exe"
)

shutil.copytree(ROOT / "qml", stage / "qml")
shutil.copytree(ROOT / "licenses", stage / "licenses")

for asset in (ROOT / "assets").glob("*.png"):
    shutil.copy2(asset, stage / asset.name)

print("[5/6] Creating ZIP", flush=True)

with zipfile.ZipFile(
    package, "w", zipfile.ZIP_DEFLATED
) as z:
    for file in sorted(stage.rglob("*")):
        if file.is_file():
            z.write(file, file.relative_to(stage))

print("[6/6] Checking ZIP", flush=True)

with zipfile.ZipFile(package) as z:
    if z.testzip() is not None:
        sys.exit("ZIP validation failed")

sha256 = hashlib.sha256(package.read_bytes()).hexdigest()

print("\nPACKAGE BUILD SUCCESS")
print("Package:", package)
print("Size:", package.stat().st_size)
print("SHA256:", sha256)
print("Vehicle tested: NO")
print("Vehicle release ready: NO")
