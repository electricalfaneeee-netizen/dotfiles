import "../../theme"
import "../../services/"

import Quickshell
import QtQuick

PanelWindow {
    visible: Wallpaper.wheelOpen
    color: "transparent"

    anchors {
	top: true
	bottom: true
	left: true
	right: true
    }

    Rectangle {
	anchors.fill: parent
	color: Qt.alpha(Visual.background, 0.3)

	MouseArea {
	    anchors.fill: parent
	    onClicked: Wallpaper.toggleWheel()
	}
    }
}
