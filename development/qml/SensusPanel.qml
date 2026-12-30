import QtQuick 2.0
// Integration shell. No native vehicle service is implemented in this source distribution.
// The host must independently enforce its driver-distraction restrictions.
Rectangle {
    id: panel
    width: 748; height: 840; color: "#101b28"
    property var vehicleSafetyService: null
    property bool hostForeground: false
    // Unknown, disconnected, stale or not positively confirmed -> no game surface.
    readonly property bool allowed: hostForeground === true && vehicleSafetyService !== null && vehicleSafetyService !== undefined && vehicleSafetyService.valid === true && vehicleSafetyService.fresh === true && vehicleSafetyService.parked === true && vehicleSafetyService.gamePermitted === true
    property var scores: ({})
    property bool touchConfirmed: false
    property bool canRequestFullScreen: false
    signal fullScreenAsked()
    onHostForegroundChanged: if (!hostForeground) touchConfirmed = false

    GameButton {
        id: fullscreenButton
        objectName: "fullscreenButton"
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 6
        width: Math.min(220, Math.max(0, parent.width - 12))
        height: Math.min(64, Math.max(0, parent.height * 0.24))
        label: "Pełny ekran"
        visible: panel.canRequestFullScreen
        enabled: visible && panel.hostForeground
        onClicked: panel.fullScreenAsked()
    }

    Item {
        id: content
        anchors.fill: parent
        anchors.topMargin: fullscreenButton.visible ? fullscreenButton.height + 12 : 0
        clip: true
        GameView {
            id: game
            objectName: "gameView"
            anchors.fill: parent
            visible: panel.allowed && panel.visible
            enabled: visible
            onRecordChanged: panel.scores[difficulty] = score
            onRecordRequested: best = panel.scores[difficulty] || 0
        }
        Column {
            visible: !panel.allowed
            anchors.centerIn: parent; width: parent.width * .82; spacing: Math.min(20, parent.height * .025)
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: "#edf3f7"; font.pixelSize: Math.max(1, Math.min(32, content.height * .12)); font.bold: true; text: "Klocki" }
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: "#a9bfce"; font.pixelSize: Math.max(1, Math.min(23, content.height * .10)); text: "Gra dostępna wyłącznie na postoju. Brak potwierdzenia dostępności." }
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: "#75ddcb"; font.pixelSize: Math.max(1, Math.min(20, content.height * .08)); text: "Tryb testowy" }
            GameButton {
                width: parent.width; height: Math.min(66, content.height * .24)
                label: panel.touchConfirmed ? "Dotyk: OK" : "Sprawdź dotyk"
                enabled: panel.hostForeground && !panel.touchConfirmed
                onClicked: panel.touchConfirmed = true
            }
        }
    }
}
