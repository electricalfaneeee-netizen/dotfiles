import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Widgets
import QtQuick

Item {
    id: nodeContainer
    implicitHeight: Scaling.px(164)
    implicitWidth: Scaling.px(164)

    property string wallPath: Wallpaper.allWallpapers[index]
    property bool isCurrent: Wallpaper.currentWallpaper === wallPath
    property real angle: (index / wheelRepeater.count) * 2 * Math.PI - Math.PI / 2

    x: wallpaperWheel.centerX + wallpaperWheel.orbitRadius * Math.cos(angle) - (width / 2)
    y: wallpaperWheel.centerY + wallpaperWheel.orbitRadius * Math.sin(angle) - (height / 2)

    scale: orbitMouse.pressed ? 0.95 : (orbitMouse.containsMouse || isCurrent ? 1.06 : 1.0)
    Behavior on scale {
	NumberAnimation { duration: 160; easing.type: Easing.OutQuart }
    }

    // Circular Wallpaper Thumbnail
    ClippingRectangle {
	anchors.fill: parent
	radius: height / 2
	color: Visual.surfaceContainerHigh

	Image {
	    anchors.fill: parent
	    source: Qt.resolvedUrl(nodeContainer.wallPath)
	    fillMode: Image.PreserveAspectCrop
	    sourceSize.width: Scaling.px(320)
	    sourceSize.height: Scaling.px(320)
	}
    }

    // Crisp 1.5px Rim Overlay
    Rectangle {
	anchors.fill: parent
	radius: height / 2
	color: "transparent"
	border.width: (nodeContainer.isCurrent || Wallpaper.selectedSlot !== -1) ? 2 : 1
	border.color: (nodeContainer.isCurrent || orbitMouse.containsMouse)
		      ? Visual.tertiary
		      : (Wallpaper.selectedSlot !== -1 
			 ? Qt.alpha(Visual.tertiary, 0.45) 
			 : Qt.alpha(Visual.outlineVariant, 0.65))

	Behavior on border.color { ColorAnimation { duration: 150 } }
    }

    MouseArea {
	id: orbitMouse
	anchors.fill: parent
	hoverEnabled: true
	cursorShape: Qt.PointingHandCursor
	onClicked: Wallpaper.handleWheelClick(nodeContainer.wallPath)
    }
}

