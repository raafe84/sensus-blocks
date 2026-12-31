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
    // Design coordinates are the 748 x 840 fullscreen content area.
    // The existing uniform scaling preserves square pieces at every host size.
    Item {
        id: stage
        objectName: "gameStage"
        width: 748; height: 840; anchors.centerIn: parent
        scale: root.scaleUnit
        transformOrigin: Item.Center

        Rectangle {
            id: field
            objectName: "playField"
            property real cellSize: 50
            x: 22; y: 8
            width: Engine.COLS * cellSize
            height: Engine.ROWS * cellSize
            radius: 4; color: "#0a1420"; border.color: "#3a5668"
            Repeater {
                model: Engine.ROWS * Engine.COLS
                Rectangle {
                    property int bx: index % Engine.COLS
                    property int by: Math.floor(index / Engine.COLS)
                    property int v: root.frame.board[by][bx]
                    x: bx * field.cellSize; y: by * field.cellSize
                    width: field.cellSize; height: field.cellSize
                    color: "transparent"; border.color: "#263b4a"
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 3
                        radius: 5; color: v ? Engine.PALETTE[v] : "transparent"
                    }
                }
            }
            Repeater {
                model: root.frame.ghost
                Rectangle {
                    x: modelData[0] * field.cellSize + 5
                    y: modelData[1] * field.cellSize + 5
                    width: field.cellSize - 10; height: field.cellSize - 10
                    color: "transparent"; radius: 4
                    border.color: "#8aa8b8"; border.width: 2; opacity: .7
                }
            }
            Rectangle {
                anchors.fill: parent; radius: 8; color: "#ed0d1a26"
                visible: root.frame.status !== "playing"
                Column {
                    anchors.centerIn: parent; width: Math.min(320, field.width - 48); spacing: 12
                    Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: "#edf3f7"; font.bold: true; font.pixelSize: 27; text: root.frame.status === "over" ? "Koniec gry" : root.frame.status === "paused" ? "Pauza" : "Ułóż pełny rząd" }
                    Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: "#a9bfce"; font.pixelSize: 16; text: root.frame.status === "over" ? "Wynik: "+root.frame.score+" · Rzędy: "+root.frame.lines : root.frame.status === "paused" ? "Twój układ czeka." : "Łącz spadające kształty. Pełne rzędy znikają." }
                    GameButton { width: parent.width; height: 50; visible: root.frame.status !== "paused"; label: Engine.MODES[root.mode].name; onClicked: { var list=["easy","normal","hard"]; root.mode=list[(list.indexOf(root.mode)+1)%3]; root.best=0; root.recordRequested(root.mode) } }
                    GameButton { objectName: "startGameButton"; width: parent.width; height: 62; primary: true; label: root.frame.status === "paused" ? "Wznów" : "Graj"; onClicked: { if(root.frame.status === "paused") root.toggle(); else root.start() } }
                }
            }
        }

        Text {
            x: 442; y: 8; text: "Klocki"; color: "#edf3f7"
            font.pixelSize: 32; font.bold: true
        }
        Repeater {
            model: ["WYNIK", "REKORD", "POZIOM", "RZĘDY"]
            Rectangle {
                objectName: "statCard" + index
                x: 442 + (index % 2) * 145
                y: 60 + Math.floor(index / 2) * 67
                width: 137; height: 59
                radius: 8; color: "#1b2b3b"; border.color: "#304658"
                Text { x: 11; y: 6; text: modelData; font.pixelSize: 12; color: "#a9bfce" }
                Text {
                    x: 11; y: 22; width: parent.width - 22; height: 32
                    text: [root.frame.score, root.best, root.frame.level, root.frame.lines][index]
                    font.pixelSize: 25; fontSizeMode: Text.Fit; minimumPixelSize: 12
                    color: "#edf3f7"; font.bold: true
                }
            }
        }
        Rectangle {
            objectName: "nextPieceCard"
            x: 442; y: 203; width: 282; height: 110
            radius: 9; color: "#1b2b3b"; border.color: "#304658"
            Text { anchors.horizontalCenter: parent.horizontalCenter; y: 8; text: "NASTĘPNY"; font.pixelSize: 14; color: "#a9bfce" }
            Item {
                property var dim: Engine.bounds(root.frame.next)
                property real previewCell: Math.min(28, 76 / Math.max(1, dim[1]))
                width: dim[0] * previewCell; height: dim[1] * previewCell
                anchors.centerIn: parent; anchors.verticalCenterOffset: 12
                Repeater {
                    model: root.frame.next
                    Rectangle {
                        x: modelData[0] * parent.previewCell; y: modelData[1] * parent.previewCell
                        width: parent.previewCell - 3; height: parent.previewCell - 3
                        radius: 4; color: root.frame.nextColor
                    }
                }
            }
        }
        Rectangle {
            objectName: "streakCard"
            x: 442; y: 323; width: 282; height: 49
            radius: 8; color: "#1b2b3b"; border.color: "#304658"
            Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: "SERIA"; font.pixelSize: 15; color: "#a9bfce" }
            Text { anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; text: root.frame.streak; font.pixelSize: 25; font.bold: true; color: "#75ddcb" }
        }
        GameButton {
            objectName: "pauseButton"
            x: 442; y: 390; width: 282; height: 52
            label: root.frame.status === "paused" ? "Wznów" : "Pauza"
            enabled: root.frame.status === "playing" || root.frame.status === "paused"
            onClicked: root.toggle()
        }
        GameButton {
            objectName: "newGameButton"
            x: 442; y: 452; width: 282; height: 52
            label: "Nowa gra"
            onClicked: { root.game.pause(); root.game.status="ready"; root.sync(); root.clock() }
        }
        Text {
            x: 442; y: 525; width: 282; height: 156; wrapMode: Text.WordWrap
            text: root.notice; font.pixelSize: 22; color: "#75ddcb"
        }
        GameButton {
            objectName: "lowerButton"
            x: 442; y: 700; width: 282; height: 62
            label: "↓ Opuść"; enabled: root.frame.status === "playing"
            onClicked: root.command("down")
        }
        Repeater {
            model: ["← Lewo", "↻ Obrót", "→ Prawo", "⇣ Zrzut"]
            GameButton {
                objectName: ["leftButton","rotateButton","rightButton","dropButton"][index]
                x: 16 + index * 181; y: 770; width: 173; height: 62
                label: modelData; primary: index === 3
                enabled: root.frame.status === "playing"
                onClicked: root.command(["left","rotate","right","drop"][index])
            }
        }
    }
}
