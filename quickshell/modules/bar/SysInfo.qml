import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: sysPill
    implicitHeight: Scaling.px(46)
    implicitWidth: infoRow.implicitWidth + Scaling.px(28)
    radius: Scaling.px(14)

    color: (PanelState.isOpen || sysMouse.containsMouse) ? Visual.primaryContainer : Visual.surfaceContainer
    border.width: 1.5
    border.color: (PanelState.isOpen || sysMouse.containsMouse) ? Visual.tertiary : Visual.tertiaryContainer
    scale: sysMouse.pressed ? 0.95 : 1.0

    Behavior on color { ColorAnimation { duration: 130 } }
    Behavior on border.color { ColorAnimation { duration: 130 } }
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }

    Rectangle {
        anchors.fill: parent
        anchors.margins: Scaling.px(3)
        radius: Scaling.px(11)
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha(Visual.primaryContainer, PanelState.isOpen ? 0.85 : 0.5)
    }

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

        Text { text: "\uf240"; color: Visual.tertiary; font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(16) } }
        Text {
            text: sysPill.batText
            color: (PanelState.isOpen || sysMouse.containsMouse) ? Visual.textOnPrimaryContainer : Visual.onSurface
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(14); bold: true; letterSpacing: 0.5 }
        }
        Text {
            text: "\uf054"
            color: PanelState.isOpen ? Visual.tertiary : Visual.onSurfaceVariant
            font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(11) }
            rotation: PanelState.isOpen ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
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

