"""Produce offline browser and QML source artifacts. No downloads or flashing."""
from pathlib import Path
import shutil
root = Path(__file__).resolve().parents[1]
engine = (root / "src/engine.js").read_text(encoding="utf-8")
template = (root / "src/mobile.template.html").read_text(encoding="utf-8")
(root / "SensusBlocks.html").write_text(template.replace("__ENGINE__", engine), encoding="utf-8")
engine_qml = engine.split('if(typeof module!==')[0]
(root / "qml/Engine.js").write_text(".pragma library\n" + engine_qml, encoding="utf-8")
print("Built SensusBlocks.html and qml/Engine.js")
