import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Hyprland
import QtQuick

Rectangle {
    id: menuBtn
    implicitHeight: Scaling.px(46)
    implicitWidth: Scaling.px(50)
    radius: Scaling.px(14)

    color: btnMouse.containsMouse ? Visual.primaryContainer : Visual.surfaceContainer
    border.width: 1.5
    border.color: btnMouse.containsMouse ? Visual.tertiary : Visual.primaryContainer
    scale: btnMouse.pressed ? 0.93 : 1.0

    Behavior on color { ColorAnimation { duration: 130 } }
    Behavior on border.color { ColorAnimation { duration: 130 } }
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }

    Rectangle {
        anchors.fill: parent
        anchors.margins: Scaling.px(3)
        radius: Scaling.px(11)
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha(Visual.tertiaryContainer, btnMouse.containsMouse ? 0.85 : 0.45)
    }

    Text {
        anchors.centerIn: parent
        text: "\uf002"
        color: btnMouse.containsMouse ? Visual.tertiary : Visual.onSurface
        font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(18) }
        Behavior on color { ColorAnimation { duration: 130 } }
    }

    MouseArea {
        id: btnMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Hyprland.dispatch('hl.dsp.exec_cmd("rofi -show drun")')
    }
}

