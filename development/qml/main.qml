import QtQuick 2.0
// Host-sized transparent view; the app never takes over the whole display.
Item {
    id: root
    width: 768; height: 1024
    property int safeX: 0
    property int safeY: 0
    property int safeWidth: 0
    property int safeHeight: 0
    property int hostForeground: 0
    property int layoutState: 0
    property int fullscreenAvailable: 0
    signal fullScreenAsked()

    SensusPanel {
        x: root.safeX; y: root.safeY
        width: Math.max(0,root.safeWidth)
        height: Math.max(0,root.safeHeight)
        hostForeground: root.hostForeground === 1
        visible: hostForeground && width > 0 && height > 0
        clip: true
        canRequestFullScreen: root.fullscreenAvailable === 1 && root.layoutState === 3 && root.hostForeground === 1
        onFullScreenAsked: root.fullScreenAsked()
        // No validated native parking provider is included.
    }
}
