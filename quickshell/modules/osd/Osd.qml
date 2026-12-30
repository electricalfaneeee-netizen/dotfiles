import "../../theme"
import "../../services"

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: osd
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    WlrLayershell.layer: WlrLayer.Overlay

    visible: osdContent.opacity > 0
    mask: Region {}

    implicitWidth: Scaling.px(320)
    implicitHeight: Scaling.px(52)
    color: "transparent"

    anchors.bottom: true
    margins.bottom: Scaling.px(44)

    property string mode: "volume"
    property real currentValue: 0.0
    property bool isMuted: false
    property bool capsOn: false
    property int lastCapsState: -1
    property bool active: false

    function show(newMode, val = 0, muted = false) {
        if (PanelState.isOpen) { active = false; return }
        mode = newMode
        if (newMode === "volume" || newMode === "brightness") {
            if (!(newMode === "volume" && muted && val <= 0 && currentValue > 0)) {
                currentValue = Math.max(0, Math.min(1, val))
            }
            isMuted = muted
        }
        active = true
        visibilityTimer.restart()
    }

    Timer { id: visibilityTimer; interval: 1000; onTriggered: osd.active = false }

    Process {
        id: capsProc
        command: ["sh", "-c", "cat /sys/class/leds/*capslock*/brightness 2>/dev/null | head -n1"]
        stdout: SplitParser {
            onRead: data => {
                const state = parseInt(data.trim())
                if (isNaN(state)) return
                if (osd.lastCapsState !== -1 && state !== osd.lastCapsState) {
                    osd.capsOn = (state === 1)
                    osd.show("capslock")
                }
                osd.lastCapsState = state
            }
        }
    }

    Timer { interval: 150; running: true; repeat: true; onTriggered: if (!capsProc.running) capsProc.running = true }

    Connections {
        target: PanelState
        function onIsOpenChanged() { if (PanelState.isOpen) { osd.active = false; visibilityTimer.stop() } }
    }

    Connections {
        target: Audio
        function onVolumeChanged(newValue) { osd.show("volume", newValue, Audio.muted ?? false) }
        function onMuteChanged(newState) {
            const preservedVol = osd.currentValue > 0 ? osd.currentValue : (Audio.volume ?? 0)
            osd.show("volume", preservedVol, newState)
        }
    }

    Connections {
        target: Brightness
        function onBrightnessChanged(newValue) { osd.show("brightness", newValue, false) }
    }

    Rectangle {
        id: osdContent
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Visual.surfaceContainerLow, 0.92)
        border.width: 1
        border.color: (osd.mode === "capslock" && osd.capsOn)
                      ? Qt.alpha(Visual.error, 0.8)
                      : Qt.alpha(Visual.outlineVariant, 0.55)

        opacity: (osd.active && !PanelState.isOpen) ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        Text {
            visible: osd.mode === "capslock"
            anchors.centerIn: parent
            text: osd.capsOn ? "CAPS LOCK ON" : "CAPS LOCK OFF"
            color: osd.capsOn ? Visual.error : Visual.onSurfaceVariant
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(12); bold: true; letterSpacing: 1.5 }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Scaling.px(18)
            anchors.rightMargin: Scaling.px(18)
            spacing: Scaling.px(12)

            Item {
                Layout.preferredWidth: Scaling.px(22)
                Layout.preferredHeight: Scaling.px(22)
                Layout.alignment: Qt.AlignVCenter

                Text {
                    anchors.centerIn: parent
                    text: {
                        if (osd.mode === "capslock") return osd.capsOn ? "\uf062" : "\uf063"
                        if (osd.mode === "brightness") return "\uf185"
                        if (osd.isMuted || osd.currentValue <= 0) return "\uf026"
                        return "\uf028"
                    }
                    color: {
                        if (osd.mode === "capslock") return osd.capsOn ? Visual.error : Visual.onSurfaceVariant
                        if (osd.mode === "volume" && osd.isMuted) return Visual.error
                        return Visual.tertiary
                    }
                    font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(17) }
                }
            }

            Rectangle {
                visible: osd.mode !== "capslock"
                Layout.fillWidth: true
                Layout.preferredHeight: Scaling.px(8)
                radius: height / 2
                color: Visual.background
                clip: true

                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * osd.currentValue
                    color: (osd.mode === "volume" && osd.isMuted) ? Visual.onSurfaceVariant : Visual.primary
                    Behavior on width { NumberAnimation { duration: 75; easing.type: Easing.OutQuad } }
                }
            }

            Text {
                visible: osd.mode !== "capslock"
                text: Math.round(osd.currentValue * 100) + "%"
                color: (osd.mode === "volume" && osd.isMuted) ? Visual.onSurfaceVariant : Visual.onSurface
                font { family: Visual.fontFamily; pixelSize: Scaling.sp(12); weight: Font.Medium }
                Layout.preferredWidth: Scaling.px(38)
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}

