import "../../theme"
import "../../services/"

import Quickshell
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: wallpaperBtn
    implicitHeight: Scaling.px(40)
    implicitWidth: Scaling.px(60)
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

    RowLayout {
        id: wallpaperRow
        anchors.centerIn: parent
        spacing: Scaling.px(8)

	Text {
	    text: "󰋩"
	    color: wallpaperBtnMouse.containsMouse ? Visual.tertiary : Visual.onSurface
	    font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(20) }
	    Behavior on color { ColorAnimation { duration: 150 } }
	}

        Text {
            text: "\uf078"
            color: Wallpaper.wheelOpen ? Visual.tertiary : Visual.onSurfaceVariant
            font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(10) }
            rotation: Wallpaper.wheelOpen ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: 200; easing.type: Easing.OutQuart } }
        }
    }

    MouseArea {
        id: wallpaperBtnMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Wallpaper.toggleWheel()
    }

}
