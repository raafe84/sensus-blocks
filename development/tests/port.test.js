/* Structural and policy checks only, not a Qt/vehicle runtime test. */
const assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path");
const root=path.join(__dirname,"..");
const qml=fs.readFileSync(path.join(root,"qml/SensusPanel.qml"),"utf8");
const policy=qml.match(/readonly property bool allowed:\s*([\s\S]*?)\n\s*property var scores/)[1];
const allowed=Function("hostForeground","vehicleSafetyService","return ("+policy+")");
const confirmed={valid:true,fresh:true,parked:true,gamePermitted:true};
assert.equal(allowed(false,confirmed),false);
assert.equal(allowed(true,null),false);
assert.equal(allowed(true,undefined),false);
assert.equal(allowed(true,confirmed),true);
for(const field of Object.keys(confirmed)){
  for(const value of [false,null,undefined,0,1,"true"]){
    assert.equal(allowed(true,{...confirmed,[field]:value}),false,field+" "+value);
  }
}
assert.equal(allowed(true,{}),false);
const main=fs.readFileSync(path.join(root,"qml/main.qml"),"utf8");
assert(main.includes("SensusPanel {"));
assert(!main.includes("DesktopPreview"));
assert(!main.includes("vehicleSafetyService:"));
for(const name of fs.readdirSync(path.join(root,"qml")).filter(x=>x.endsWith(".qml"))){
  assert(fs.readFileSync(path.join(root,"qml",name),"utf8").startsWith("import QtQuick 2.0\n"));
}
console.log("PASS SDK structure and QML gate: unconfirmed, stale, moving, restricted and background cases stay locked.");
