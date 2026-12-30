/* Application structure checks */

const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const root = path.join(__dirname, "..");

const main = fs.readFileSync(
    path.join(root, "qml/main.qml"), "utf8"
);

assert(main.includes("SensusPanel {"));
assert(!main.includes("DesktopPreview"));
assert(!main.includes("vehicleSafetyService:"));

for (const name of fs.readdirSync(
    path.join(root, "qml")
).filter(x => x.endsWith(".qml"))) {

    const content = fs.readFileSync(
        path.join(root, "qml", name), "utf8"
    ).replace(/\r\n/g, "\n");

    assert(
        content.startsWith("import QtQuick 2.0\n"),
        "Invalid QtQuick version: " + name
    );
}

const panel = fs.readFileSync(path.join(root, "qml/SensusPanel.qml"), "utf8");
const native = fs.readFileSync(path.join(root, "native/shell.cpp"), "utf8");
assert(main.includes("root.layoutState === 3"));
assert(main.includes("onFullScreenAsked: root.fullScreenAsked()"));
assert(panel.includes("onClicked: panel.fullScreenAsked()"));
assert(panel.includes("visible: panel.canRequestFullScreen"));
assert(native.includes("requestFullScreenView@QIVIBuiltInSystemUI"));
assert(native.includes('"2fullScreenAsked()",this,"1onFull()"'));
assert(native.includes("l.layoutState!=3 || !safe_region("));
console.log("PASS SDK and QML application structure / fullscreen wiring.");
