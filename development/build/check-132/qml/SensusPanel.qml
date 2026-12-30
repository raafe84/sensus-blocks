import QtQuick 2.0
// Integration shell. No native vehicle service is implemented in this source distribution.
// The host must independently enforce its driver-distraction restrictions.
Rectangle {
    id: panel
    width: 748; height: 840; color: "#101b28"
    property var vehicleSafetyService: null
    property bool hostForeground: false
    // Unknown, disconnected, stale or not positively confirmed -> no game surface.
    readonly property bool allowed: hostForeground && vehicleSafetyService !== null && vehicleSafetyService !== undefined &&
        vehicleSafetyService.valid === true &&
        vehicleSafetyService.fresh === true &&
        vehicleSafetyService.parked === true &&
        vehicleSafetyService.gamePermitted === true
    property var scores: ({})
    property bool touchConfirmed: false
    onHostForegroundChanged: if (!hostForeground) touchConfirmed = false
    GameView {
        id: game
        anchors.fill: parent
        visible: panel.allowed && panel.visible
        enabled: visible
        onRecordChanged: panel.scores[difficulty] = score
        onRecordRequested: best = panel.scores[difficulty] || 0
    }
    Column {
        visible: !panel.allowed
        anchors.centerIn: parent; width: parent.width * .82; spacing: 20
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: "#edf3f7"; font.pixelSize: 32; font.bold: true; text: "Klocki+" }
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: "#a9bfce"; font.pixelSize: 23; text: "Gra dostępna wyłącznie na postoju. Brak potwierdzenia dostępności." }
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: "#75ddcb"; font.pixelSize: 20; text: "Test uruchomienia: 1.3.2" }
        GameButton {
            width: parent.width; height: 66
            label: panel.touchConfirmed ? "Dotyk: OK" : "Sprawdź dotyk"
            enabled: panel.hostForeground && !panel.touchConfirmed
            onClicked: panel.touchConfirmed = true
        }
    }
}
