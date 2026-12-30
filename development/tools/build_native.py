
import sys
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SDK = Path.home() / "OpenIHU" / "sdk"
SAMPLE = SDK / "samples" / "dim-custom-image"
SRC = ROOT / "native"
OUT = ROOT / "build" / "native"

sys.path.insert(0, str(SAMPLE / "ihu"))
import toolchain

OUT.mkdir(parents=True, exist_ok=True)

tc = toolchain.Ihu(str(SDK), str(OUT))

tc.imports("coredll", [
    str(SDK / "spec" / "coredll.spec"),
    str(SAMPLE / "ihu" / "coredll_more.spec")
])

tc.cxx_imports("qt", str(SRC / "qt.imports"))

name = sys.argv[1] if len(sys.argv) > 1 else "Klocki"
version = sys.argv[2] if len(sys.argv) > 2 else "1.3.3-test"

flags = [
    "-Wall",
    f'-DAPP_NAME=L"{name}"',
    f'-DAPP_VERSION=L"{version}"'
]

objects = []

for filename in ("main.cpp", "shell.cpp"):
    source = SRC / filename
    obj = OUT / (source.stem + ".o")

    subprocess.check_call(
        tc.cxx + tc.cflags + tc.cxxflags
        + flags
        + ["-c", "-o", str(obj), str(source)]
    )

    objects.append(str(obj))

exe = tc.link(
    "SensusBlocksDev.exe",
    objects,
    ["coredll", "qt"]
)

subprocess.check_call([
    sys.executable,
    str(ROOT / "tools" / "verify_ihu.py"),
    "--sdk", str(SDK),
    "--exe", str(exe)
])

print("\nBUILD SUCCESS")
print(exe)
