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
                const currentIdx = Wallpaper.allWallpapers.indexOf(Wallpaper.currentWallpaper)
                wallpaperWheel.focusedIndex = currentIdx >= 0 ? currentIdx : 0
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

        function stepSelection(delta) {
            const count = Wallpaper.allWallpapers.length
            if (count <= 0) return
            const next = (wallpaperWheel.focusedIndex + delta + count) % count
            wallpaperWheel.focusedIndex = next
            if (count > wallpaperWheel.maxVisibleSlots) {
                wallpaperWheel.targetScrollIndex += delta
            }
        }

        Keys.onEscapePressed: (event) => {
            if (!Wallpaper.wheelOpen) return
            event.accepted = true
            if (Wallpaper.selectedSlot !== -1) {
                Wallpaper.selectedSlot = -1
            } else {
                Wallpaper.toggleWheel()
            }
        }

        Keys.onLeftPressed: (event) => {
            if (!Wallpaper.wheelOpen) return
            event.accepted = true
            stepSelection(-1)
        }

        Keys.onRightPressed: (event) => {
            if (!Wallpaper.wheelOpen) return
            event.accepted = true
            stepSelection(1)
        }

        Keys.onUpPressed: (event) => {
            if (!Wallpaper.wheelOpen) return
            event.accepted = true
            stepSelection(-1)
        }

        Keys.onDownPressed: (event) => {
            if (!Wallpaper.wheelOpen) return
            event.accepted = true
            stepSelection(1)
        }

        Keys.onPressed: (event) => {
            if (!Wallpaper.wheelOpen) return
            if (event.key === Qt.Key_H || event.key === Qt.Key_K) {
                event.accepted = true
                stepSelection(-1)
            } else if (event.key === Qt.Key_L || event.key === Qt.Key_J) {
                event.accepted = true
                stepSelection(1)
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                event.accepted = true
                const path = Wallpaper.allWallpapers[wallpaperWheel.focusedIndex]
                if (path) Wallpaper.handleWheelClick(path)
            } else if (event.key === Qt.Key_1) {
                event.accepted = true
                Wallpaper.selectSlot(0)
            } else if (event.key === Qt.Key_2) {
                event.accepted = true
                Wallpaper.selectSlot(1)
            } else if (event.key === Qt.Key_3) {
                event.accepted = true
                Wallpaper.selectSlot(2)
            }
        }

        function handleWheelDelta(wheel) {
            if (Wallpaper.allWallpapers.length <= 0) return

            let delta = 0
            if (wheel.angleDelta.y !== 0 || wheel.angleDelta.x !== 0) {
                delta = Math.abs(wheel.angleDelta.y) >= Math.abs(wheel.angleDelta.x)
                        ? wheel.angleDelta.y
                        : wheel.angleDelta.x
            } else if (wheel.pixelDelta.y !== 0 || wheel.pixelDelta.x !== 0) {
                delta = Math.abs(wheel.pixelDelta.y) >= Math.abs(wheel.pixelDelta.x)
                        ? wheel.pixelDelta.y * 2
                        : wheel.pixelDelta.x * 2
            }

            if (delta === 0) return

            if ((delta > 0 && wallpaperWheel.scrollAccumulator < 0) ||
                (delta < 0 && wallpaperWheel.scrollAccumulator > 0)) {
                wallpaperWheel.scrollAccumulator = 0
            }

            wallpaperWheel.scrollAccumulator += delta

            const threshold = 120
            while (Math.abs(wallpaperWheel.scrollAccumulator) >= threshold) {
                const step = wallpaperWheel.scrollAccumulator > 0 ? -1 : 1
                stepSelection(step)
                wallpaperWheel.scrollAccumulator += (wallpaperWheel.scrollAccumulator > 0 ? -threshold : threshold)
            }

            wheel.accepted = true
        }

        MouseArea {
            anchors.fill: parent
            enabled: Wallpaper.wheelOpen
            onWheel: (wheel) => scrim.handleWheelDelta(wheel)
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
            anchors.verticalCenterOffset: Scaling.px(36) * (1 - wheelWindow.animProgress)
            scale: 0.92 + (0.08 * wheelWindow.animProgress)

            Behavior on border.color { ColorAnimation { duration: 160 } }

            readonly property real centerX: width / 2
            readonly property real centerY: height / 2
            readonly property real baseOrbitRadius: (width / 2) - Scaling.px(28)
            readonly property real orbitRadius: baseOrbitRadius * (0.65 + 0.35 * wheelWindow.animProgress)

            readonly property int maxVisibleSlots: 10
            property int focusedIndex: 0
            property real targetScrollIndex: 0
            property real scrollIndex: 0
            property real scrollAccumulator: 0

            Behavior on scrollIndex {
                NumberAnimation { duration: 240; easing.type: Easing.OutQuart }
            }

            onTargetScrollIndexChanged: scrollIndex = targetScrollIndex

            Connections {
                target: Wallpaper
                function onWheelOpenChanged() {
                    if (!Wallpaper.wheelOpen) {
                        wallpaperWheel.targetScrollIndex = 0
                        wallpaperWheel.scrollIndex = 0
                        wallpaperWheel.scrollAccumulator = 0
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: Wallpaper.wheelOpen
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onWheel: (wheel) => scrim.handleWheelDelta(wheel)
            }

            // Subtle orbital track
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

            // Clean collapsed overflow pill anchored at the bottom gap (replaces cluttered thumbnail pile)
            Rectangle {
                readonly property int overflowCount: Math.max(0, wheelRepeater.count - wallpaperWheel.maxVisibleSlots - 1)
                visible: overflowCount > 0 && wheelWindow.animProgress > 0.15
                opacity: wheelWindow.animProgress
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Scaling.px(14)
		anchors.verticalCenterOffset: Scaling.px(36) * (1 - wheelWindow.animProgress)
                z: 45
                implicitHeight: Scaling.px(26)
                implicitWidth: overflowRow.implicitWidth + Scaling.px(16)
                radius: height / 2
                color: Visual.surfaceContainer
                border.width: 1
                border.color: Qt.alpha(Visual.outlineVariant, 0.65)

                RowLayout {
                    id: overflowRow
                    anchors.centerIn: parent
		    anchors.horizontalCenterOffset: Scaling.px(1)
		    anchors.verticalCenterOffset: Scaling.px(1)
                    spacing: Scaling.px(6)

                    // Tiny 2-dot depth indicator instead of stacked full thumbnails
                    Rectangle {
                        width: Scaling.px(5)
                        height: Scaling.px(5)
                        radius: width / 2
                        color: Visual.tertiary
                    }

                    Text {
                        text: "+" + parent.parent.overflowCount + " MORE"
                        color: Visual.onSurfaceVariant
                        font {
                            family: Visual.fontFamily
                            pixelSize: Scaling.sp(10)
                            bold: true
                            letterSpacing: 1.4
                        }
                    }
                }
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

