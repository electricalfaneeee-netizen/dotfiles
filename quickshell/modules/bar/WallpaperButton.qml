import "../../theme"
import "../../services/"

import Quickshell
import QtQuick

Rectangle {
    id: wallpaperBtn
    implicitHeight: Scaling.px(40)
    implicitWidth: Scaling.px(40)
    radius: Scaling.px(12)

    color: (Wallpaper.wheelOpen || wallpaperBtnMouse.containsMouse) ? Visual.primaryContainer : Visual.surfaceContainer
    border.width: 1
    border.color: (Wallpaper.wheelOpen || wallpaperBtnMouse.containsMouse)
                  ? Qt.alpha(Visual.tertiary, 0.75)
                  : Qt.alpha(Visual.outlineVariant, 0.5)
    scale: wallpaperBtnMouse.pressed ? 0.94 : 1.0

    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on border.color { ColorAnimation { duration: 150 } }
    Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

    Text {
        anchors.centerIn: parent
        text: "󰋩"
        color: wallpaperBtnMouse.containsMouse ? Visual.tertiary : Visual.onSurface
        font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(20) }
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    MouseArea {
        id: wallpaperBtnMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Wallpaper.toggleWheel()
    }

}
