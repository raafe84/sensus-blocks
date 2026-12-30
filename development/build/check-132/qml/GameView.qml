import QtQuick 2.0
import "Engine.js" as Engine

Rectangle {
    id: root
    width: 748
    height: 840
    color: "#101b28"
    property var game: new Engine.Game()
    property var frame: game.frame()
    property string mode: "normal"
    property int best: 0
    property string notice: ""
    // Host can supply a persistent record store. In a desktop preview this is session only.
    signal recordChanged(string difficulty, int score)
    signal recordRequested(string difficulty)
    property real scaleUnit: Math.min(width/748, height/840)
    function sync() {
        var old = frame
        frame = game.frame()
        if (frame.status !== "ready" && frame.mode === mode && frame.score > best) { best = frame.score; recordChanged(mode, best) }
        if (old && old.pieces !== frame.pieces) notice = frame.lastClear ? "+" + frame.lastClear + " rzędów" : ""
    }
    function clock() { gravity.stop(); if (visible && enabled && game.status === "playing") { gravity.interval = game.interval(); gravity.start() } }
    function start() {
        if (!visible || !enabled) return
        best = 0; recordRequested(mode); notice = ""; game.reset(mode); sync(); clock()
    }
    function pause() { game.pause(); sync(); clock() }
    function toggle() {
        if (!visible || !enabled) return
        game.toggle(); sync(); clock()
    }
    function command(key) {
        if (!visible || !enabled || game.status !== "playing") return
        var old = game.pieces
        if (key === "left") game.move(-1)
        if (key === "right") game.move(1)
        if (key === "rotate") game.turn()
        if (key === "down") game.step(true)
        if (key === "drop") game.drop()
        sync()
        if (old !== game.pieces || game.status !== "playing") clock()
    }
    onVisibleChanged: { if (!visible) pause() }
    onEnabledChanged: { if (!enabled) pause() }
    Timer { id: gravity; interval: 760; repeat: true; onTriggered: { if (!root.visible || !root.enabled) { root.pause(); return } root.game.step(false); root.sync(); if (root.game.status !== "playing") stop(); else if (interval !== root.game.interval()) root.clock() } }
    focus: true
    Keys.onPressed: {
        if (event.key === Qt.Key_Left) root.command("left")
        else if (event.key === Qt.Key_Right) root.command("right")
        else if (event.key === Qt.Key_Up) root.command("rotate")
        else if (event.key === Qt.Key_Down) root.command("down")
        else if (event.key === Qt.Key_Space) root.command("drop")
        else if (event.key === Qt.Key_P) root.toggle()
        else return
        event.accepted = true
    }
    Item {
        id: stage
        width: 748; height: 840; anchors.centerIn: parent
        scale: root.scaleUnit
        transformOrigin: Item.Center
        Text { x: 24; y: 14; text: "GRA LOGICZNA"; color: "#75ddcb"; font.pixelSize: 13; font.bold: true }
        Text { x: 24; y: 34; text: "Sensus Blocks"; color: "#edf3f7"; font.pixelSize: 39; font.bold: true }
        GameButton { x: 574; y: 22; width: 150; height: 56; label: root.frame.status === "paused" ? "Wznów" : "Pauza"; enabled: root.frame.status === "playing" || root.frame.status === "paused"; onClicked: root.toggle() }
        Repeater {
            model: ["WYNIK", "REKORD", "POZIOM", "RZĘDY"]
            Rectangle {
                x: 24 + index * 177; y: 96; width: 169; height: 76
                radius: 14; color: "#1b2b3b"; border.color: "#304658"
                Text { x: 13; y: 8; text: modelData; font.pixelSize: 13; color: "#a9bfce" }
                Text { x: 13; y: 30; text: [root.frame.score,root.best,root.frame.level,root.frame.lines][index]; font.pixelSize: 30; color: "#edf3f7"; font.bold: true }
            }
        }
        Rectangle {
            id: field
            x: 100; y: 189; width: 288; height: 540; radius: 9
            color: "#0a1420"; border.color: "#3a5668"
            Repeater {
                model: Engine.ROWS * Engine.COLS
                Rectangle {
                    property int bx: index % Engine.COLS
                    property int by: Math.floor(index / Engine.COLS)
                    property int v: root.frame.board[by][bx]
                    x: bx*36; y: by*36; width: 36; height: 36
                    color: "transparent"; border.color: "#263b4a"
                    Rectangle { anchors.fill: parent; anchors.margins: 2; radius: 4; color: v ? Engine.PALETTE[v] : "transparent" }
                }
            }
            Repeater {
                model: root.frame.ghost
                Rectangle { x: modelData[0]*36+4; y: modelData[1]*36+4; width: 28; height: 28; color: "transparent"; radius: 3; border.color: "#8aa8b8"; border.width: 2; opacity: .7 }
            }
            Rectangle {
                anchors.fill: parent; radius: 8; color: "#ed0d1a26"
                visible: root.frame.status !== "playing"
                Column {
                    anchors.centerIn: parent; width: 252; spacing: 12
                    Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: "#edf3f7"; font.bold: true; font.pixelSize: 27; text: root.frame.status === "over" ? "Koniec gry" : root.frame.status === "paused" ? "Pauza" : "Ułóż pełny rząd" }
                    Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: "#a9bfce"; font.pixelSize: 16; text: root.frame.status === "over" ? "Wynik: "+root.frame.score+" · Rzędy: "+root.frame.lines : root.frame.status === "paused" ? "Twój układ czeka." : "Łącz spadające kształty. Pełne rzędy znikają." }
                    GameButton { width: parent.width; height: 50; visible: root.frame.status !== "paused"; label: Engine.MODES[root.mode].name; onClicked: { var list=["easy","normal","hard"]; root.mode=list[(list.indexOf(root.mode)+1)%3]; root.best=0; root.recordRequested(root.mode) } }
                    GameButton { width: parent.width; height: 62; primary: true; label: root.frame.status === "paused" ? "Wznów" : "Graj"; onClicked: { if(root.frame.status === "paused") root.toggle(); else root.start() } }
                }
            }
        }
        Rectangle {
            x: 412; y: 189; width: 230; height: 152; radius: 14; color: "#1b2b3b"; border.color: "#304658"
            Text { anchors.horizontalCenter: parent.horizontalCenter; y: 12; text: "NASTĘPNY"; font.pixelSize: 16; color: "#a9bfce" }
            Item {
                property var dim: Engine.bounds(root.frame.next)
                width: dim[0]*32; height: dim[1]*32; anchors.centerIn: parent; anchors.verticalCenterOffset: 13
                Repeater { model: root.frame.next; Rectangle { x: modelData[0]*32; y: modelData[1]*32; width: 29; height: 29; radius: 4; color: root.frame.nextColor } }
            }
        }
        Rectangle {
            x: 412; y: 353; width: 230; height: 110; radius: 14; color: "#1b2b3b"; border.color: "#304658"
            Text { anchors.horizontalCenter: parent.horizontalCenter; y: 10; text: "SERIA"; font.pixelSize: 16; color: "#a9bfce" }
            Text { anchors.horizontalCenter: parent.horizontalCenter; y: 29; text: root.frame.streak; font.pixelSize: 39; font.bold: true; color: "#75ddcb" }
            Text { anchors.horizontalCenter: parent.horizontalCenter; y: 82; text: "Kolejne czyszczone rzędy"; font.pixelSize: 13; color: "#a9bfce" }
        }
        GameButton { x: 412; y: 475; width: 230; height: 62; label: "Nowa gra"; onClicked: { root.game.pause(); root.game.status="ready"; root.sync(); root.clock() } }
        GameButton { x: 412; y: 550; width: 230; height: 62; label: "↓  Opuść"; enabled: root.frame.status==="playing"; onClicked: root.command("down") }
        Text { x: 412; y: 633; width: 230; wrapMode: Text.WordWrap; text: root.notice; font.pixelSize: 22; color: "#75ddcb" }
        Repeater {
            model: ["← Lewo", "↻ Obrót", "→ Prawo", "⇣ Zrzut"]
            GameButton { x: 24 + index*177; y: 747; width: 169; height: 70; label: modelData; primary: index===3; enabled: root.frame.status==="playing"; onClicked: root.command(["left","rotate","right","drop"][index]) }
        }
    }
}
