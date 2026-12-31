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
    visible: true
    color: "transparent"

    focusable: Wallpaper.wheelOpen
    WlrLayershell.keyboardFocus: Wallpaper.wheelOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    Item { id: emptyMask; width: 0; height: 0 }
    mask: Region { item: Wallpaper.wheelOpen ? scrim : emptyMask }

    // Smooth radial bloom on open, compact settle on close
    readonly property real openProgress: Wallpaper.wheelOpen ? 1.0 : 0.0
    property real animProgress: 0.0

    NumberAnimation {
        id: openAnim
        target: wheelWindow
        property: "animProgress"
        to: 1.0
        duration: 280
        easing.type: Easing.OutQuart
    }

    NumberAnimation {
        id: closeAnim
        target: wheelWindow
        property: "animProgress"
        to: 0.0
        duration: 180
        easing.type: Easing.InCubic
    }

    Connections {
        target: Wallpaper
        function onWheelOpenChanged() {
            if (Wallpaper.wheelOpen) {
                closeAnim.stop()
                openAnim.restart()
                scrim.forceActiveFocus()
            } else {
                openAnim.stop()
                closeAnim.restart()
                if (scrim.activeFocus) {
                    scrim.focus = false
                }
            }
        }
    }

    Rectangle {
        id: scrim
        anchors.fill: parent
        color: Qt.alpha(Visual.background, 0.68)
        opacity: wheelWindow.animProgress
        visible: opacity > 0.001

        Keys.onEscapePressed: (event) => {
            if (!Wallpaper.wheelOpen) return
            event.accepted = true
            if (Wallpaper.selectedSlot !== -1) {
                Wallpaper.selectedSlot = -1
            } else {
                Wallpaper.toggleWheel()
            }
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
            color: Qt.alpha(Visual.surfaceContainerLow, 0.90)
            border.width: 1
            border.color: Wallpaper.selectedSlot !== -1
                          ? Qt.alpha(Visual.tertiary, 0.50)
                          : Qt.alpha(Visual.outlineVariant, 0.45)
            anchors.centerIn: parent

	    anchors.verticalCenterOffset: 50 * (1 - wheelWindow.animProgress)

            scale: 0.92 + (0.08 * wheelWindow.animProgress)

            Behavior on border.color { ColorAnimation { duration: 160 } }

            readonly property real centerX: width / 2
            readonly property real centerY: height / 2
            readonly property real baseOrbitRadius: (width / 2) - Scaling.px(28)
            readonly property real orbitRadius: baseOrbitRadius * (0.60 + 0.40 * wheelWindow.animProgress)

            // Block clicks inside the wheel from closing the scrim
            MouseArea {
                anchors.fill: parent
                enabled: Wallpaper.wheelOpen
            }

            // Subtle orbital track following the radial bloom
            Rectangle {
                anchors.centerIn: parent
                width: wallpaperWheel.orbitRadius * 2
                height: width
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: Wallpaper.selectedSlot !== -1
                              ? Qt.alpha(Visual.tertiary, 0.30)
                              : Qt.alpha(Visual.outlineVariant, 0.25)

                Behavior on border.color { ColorAnimation { duration: 160 } }
            }

            // Subtle inner aperture ring framing the circadian stack
            Rectangle {
                anchors.centerIn: parent
                width: Scaling.px(440)
                height: width
                radius: width / 2
                color: Qt.alpha(Visual.surfaceContainer, 0.58)
                border.width: 1
                border.color: Qt.alpha(Visual.outlineVariant, 0.24)
            }

            Repeater {
                id: wheelRepeater
                model: Wallpaper.allWallpapers.length

                delegate: WheelItemDelegate {}
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: Scaling.px(24)
                opacity: wheelWindow.animProgress

                Repeater {
                    id: circadianRepeater
                    model: 3
                    delegate: CircadianPillDelegate {}
                }
            }
        }
    }
}

