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

    Connections {
        target: Wallpaper
        function onWheelOpenChanged() {
            if (Wallpaper.wheelOpen) {
                scrim.forceActiveFocus()
            }
        }
    }

    Rectangle {
        id: scrim
        anchors.fill: parent
        color: Qt.alpha(Visual.background, 0.68)
        opacity: Wallpaper.wheelOpen ? 1.0 : 0.0

        Keys.onEscapePressed: {
            if (Wallpaper.selectedSlot !== -1) {
                Wallpaper.selectedSlot = -1
            } else {
                Wallpaper.toggleWheel()
            }
        }

        Behavior on opacity {
            NumberAnimation { duration: 200; easing.type: Easing.OutQuart }
        }

        MouseArea {
            anchors.fill: parent
            enabled: Wallpaper.wheelOpen
            onClicked: {
                Wallpaper.selectedSlot = -1
                Wallpaper.toggleWheel()
            }
        }

        // Main Orbital Ring Base
        Rectangle {
            id: wallpaperWheel
            implicitHeight: Scaling.px(780)
            implicitWidth: Scaling.px(780)
            radius: height / 2
            color: Qt.alpha(Visual.surfaceContainerLow, 0.88)
            border.width: 1
            border.color: Wallpaper.selectedSlot !== -1
                          ? Qt.alpha(Visual.tertiary, 0.45)
                          : Qt.alpha(Visual.outlineVariant, 0.45)
            anchors.centerIn: parent

            Behavior on border.color { ColorAnimation { duration: 180 } }

            scale: Wallpaper.wheelOpen ? 1.0 : 0.94
            Behavior on scale {
                NumberAnimation { duration: 240; easing.type: Easing.OutQuart }
            }

            readonly property real centerX: width / 2
            readonly property real centerY: height / 2
            readonly property real orbitRadius: width / 2

            // Block clicks inside the wheel from closing the scrim
            MouseArea {
                anchors.fill: parent
                enabled: Wallpaper.wheelOpen
            }

            // Subtle inner aperture ring framing the circadian stack
            Rectangle {
                anchors.centerIn: parent
                width: Scaling.px(440)
                height: width
                radius: width / 2
                color: Qt.alpha(Visual.surfaceContainer, 0.55)
                border.width: 1
                border.color: Qt.alpha(Visual.outlineVariant, 0.22)
            }

            Repeater {
                id: wheelRepeater
                model: Wallpaper.allWallpapers.length

                delegate: WheelItemDelegate {}
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: Scaling.px(24)

                Repeater {
                    id: circadianRepeater
                    model: 3
                    delegate: CircadianPillDelegate {}
                }
            }
        }
    }
}

