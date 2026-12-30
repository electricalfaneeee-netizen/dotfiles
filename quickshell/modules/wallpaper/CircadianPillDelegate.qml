import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects

Item {
    id: circadianNode
    implicitHeight: Scaling.px(100)
    implicitWidth: Scaling.px(300)

    property string rotWallPath: Wallpaper.rotationSlots[index] ?? ""
    property bool isSelected: Wallpaper.selectedSlot === index
    property bool isActive: Wallpaper.activeSlot === index

    scale: circadianMouse.pressed ? 0.95 : (circadianMouse.containsMouse || isSelected ? 1.06 : 1.0)
    Behavior on scale {
	NumberAnimation { duration: 160; easing.type: Easing.OutQuart }
    }

    ClippingRectangle {
	id: pillClip
	anchors.fill: parent
	radius: parent.height / 2
	color: Visual.surfaceContainerHigh

	layer.enabled: true
	layer.effect: MultiEffect {
	    saturation: !Wallpaper.autoRotate ? -1.0 : 0.0
	    Behavior on saturation { NumberAnimation { duration: 200; easing.type: Easing.OutQuart } }
	}

	Image {
	    anchors.fill: parent
	    source: Qt.resolvedUrl(circadianNode.rotWallPath)
	    fillMode: Image.PreserveAspectCrop
	    sourceSize.width: Scaling.px(400)
	    sourceSize.height: Scaling.px(200)
	}

	Text {
	    anchors.centerIn: parent
	    text: index === 0 ? "DAWN" : (index === 1 ? "NOON" : "DUSK")

	    color: circadianNode.isSelected
		   ? Visual.tertiary
		   : Visual.onSurface

	    font {
		family: Visual.fontFamily
		pixelSize: Scaling.sp(13)
		bold: true
		letterSpacing: 2.2
	    }

	    style: Text.Outline
	    styleColor: Qt.alpha(Visual.background, 0.85)

	    Behavior on color { ColorAnimation { duration: 150 } }
	}
    }

    Rectangle {
	anchors.fill: parent
	radius: parent.height / 2
	color: "transparent"
	border.width: (circadianNode.isSelected || circadianNode.isActive) ? 2 : 1
	border.color: (circadianNode.isSelected || circadianNode.isActive || circadianMouse.containsMouse)
		      ? Visual.tertiary
		      : Qt.alpha(Visual.outlineVariant, 0.65)

	Behavior on border.color { ColorAnimation { duration: 150 } }
    }

    MouseArea {
	id: circadianMouse
	anchors.fill: parent
	hoverEnabled: true
	acceptedButtons: Qt.LeftButton | Qt.RightButton
	cursorShape: Qt.PointingHandCursor
	onClicked: (mouse) => {
	    if (mouse.button === Qt.RightButton) {
		Wallpaper.toggleAutoRotate() // Or Wallpaper.autoRotate = !Wallpaper.autoRotate
	    } else {
		Wallpaper.selectSlot(index)
	    }
	}
    }
}

