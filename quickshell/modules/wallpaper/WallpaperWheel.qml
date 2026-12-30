import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

PanelWindow {
    id: wheelWindow
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    focusable: true

    visible: scrim.opacity > 0
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Trigger on wheelOpen rather than visible so closing fade-out releases focus immediately
    Connections {
        target: Wallpaper
        function onWheelOpenChanged() {
            if (Wallpaper.wheelOpen) {
                scrim.forceActiveFocus()
            }
        }
    }


    // Dimmed backdrop scrim with smooth fade
    Rectangle {
        id: scrim
        anchors.fill: parent
        color: Qt.alpha(Visual.background, 0.65)
        opacity: Wallpaper.wheelOpen ? 1.0 : 0.0

        Keys.onEscapePressed: {
            if (Wallpaper.selectedSlot !== -1) {
                Wallpaper.selectedSlot = -1 // Cancel slot assignment first
            } else {
                Wallpaper.toggleWheel()
            }
        }

        Behavior on opacity {
            NumberAnimation { duration: 200; easing.type: Easing.OutQuart }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                Wallpaper.selectedSlot = -1
                Wallpaper.toggleWheel()
            }
        }

        // Main Orbital Ring Base
        Rectangle {
            id: wallpaperWheel
            implicitHeight: Scaling.px(760)
            implicitWidth: Scaling.px(760)
            radius: height / 2
            color: Qt.alpha(Visual.surfaceContainerLow, 0.90)
            border.width: 1
            border.color: Qt.alpha(Visual.outlineVariant, 0.55)
            anchors.centerIn: parent

            scale: Wallpaper.wheelOpen ? 1.0 : 0.94
            Behavior on scale {
                NumberAnimation { duration: 240; easing.type: Easing.OutQuart }
            }

            property real centerX: width / 2
            property real centerY: height / 2
            property real orbitRadius: width / 2

            // Block clicks inside the wheel from closing the scrim
            MouseArea {
                anchors.fill: parent
            }

            // Subtle orbital guide track connecting the circular thumbnails
            Rectangle {
                anchors.centerIn: parent
                width: wallpaperWheel.orbitRadius * 2
                height: width
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: Qt.alpha(Visual.outlineVariant, 0.30)
            }

            Repeater {
                id: wheelRepeater
                model: Wallpaper.allWallpapers.length

                delegate: WheelItemDelegate {}
	    }

            ColumnLayout {
                anchors.centerIn: parent
                anchors.margins: Scaling.px(50)
                spacing: Scaling.px(50)

                Repeater {
                    id: circadianRepeater
                    model: 3
		    delegate: CircadianPillDelegate{}
		}
            }
        }
    }
}

