import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Hyprland
import QtQuick

Rectangle {
    id: menuBtn
    implicitHeight: Scaling.px(40)
    implicitWidth: Scaling.px(44)
    radius: Scaling.px(12)

    color: menuBtnMouse.containsMouse ? Visual.primaryContainer : Visual.surfaceContainer
    border.width: 1
    border.color: menuBtnMouse.containsMouse
                  ? Qt.alpha(Visual.tertiary, 0.75)
                  : Qt.alpha(Visual.outlineVariant, 0.5)
    scale: menuBtnMouse.pressed ? 0.94 : 1.0

    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on border.color { ColorAnimation { duration: 150 } }
    Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

    Text {
        anchors.centerIn: parent
        text: "\uf002"
        color: menuBtnMouse.containsMouse ? Visual.tertiary : Visual.onSurface
        font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(16) }
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    MouseArea {
        id: menuBtnMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Hyprland.dispatch('hl.dsp.exec_cmd("rofi -show drun")')
    }
}

