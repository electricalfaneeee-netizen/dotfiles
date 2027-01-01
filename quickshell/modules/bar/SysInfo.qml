import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: sysPill
    implicitHeight: Scaling.px(40)
    implicitWidth: infoRow.implicitWidth + Scaling.px(24)
    radius: Scaling.px(12)

    color: (PanelState.isOpen || sysMouse.containsMouse) ? Visual.primaryContainer : Visual.surfaceContainer
    border.width: 1
    border.color: (PanelState.isOpen || sysMouse.containsMouse)
                  ? Qt.alpha(Visual.tertiary, 0.75)
                  : Qt.alpha(Visual.outlineVariant, 0.5)
    scale: sysMouse.pressed ? 0.95 : 1.0

    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on border.color { ColorAnimation { duration: 150 } }
    Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

    property string batText: "100%"

    Process {
        id: batProc
        command: ["sh", "-c", "cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1"]
        running: true
        stdout: SplitParser {
            onRead: data => { if (data.trim().length > 0) sysPill.batText = data.trim() + "%" }
        }
    }

    Timer { interval: 10000; running: true; repeat: true; onTriggered: batProc.running = true }

    RowLayout {
        id: infoRow
        anchors.centerIn: parent
        spacing: Scaling.px(8)

        Text { text: "\uf240"; color: Visual.tertiary; font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(15) } }
        Text {
            text: sysPill.batText
            color: (PanelState.isOpen || sysMouse.containsMouse) ? Visual.textOnPrimaryContainer : Visual.onSurface
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(13); bold: true }
        }
        Text {
            text: "\uf078"
            color: PanelState.isOpen ? Visual.tertiary : Visual.onSurfaceVariant
            font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(10) }
            rotation: PanelState.isOpen ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: 200; easing.type: Easing.OutQuart } }
        }
    }

    MouseArea {
        id: sysMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: PanelState.toggle()
    }
}

