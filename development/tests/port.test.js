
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

console.log("PASS SDK and QML application structure.");
