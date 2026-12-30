import "../../theme"
import "../../services"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    Layout.fillWidth: true
    implicitHeight: Scaling.px(114)
    radius: Scaling.px(14)
    color: Visual.surfaceContainer
    border.width: 1
    border.color: Qt.alpha(Visual.outlineVariant, 0.5)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Scaling.px(16)
        spacing: Scaling.px(12)

        // Volume Row
        RowLayout {
            Layout.fillWidth: true
            spacing: Scaling.px(12)

            Text {
                text: Audio.muted ? "" : ""
                font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(16) }
                color: Audio.muted ? Visual.error : Visual.tertiary
                Layout.preferredWidth: Scaling.px(22)
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                id: volumeSlider
                Layout.fillWidth: true
                implicitHeight: Scaling.px(18)
                radius: height / 2
                color: Visual.background
                border.width: 1
                border.color: Qt.alpha(Visual.outlineVariant, 0.45)

                Rectangle {
                    id: volFill
                    height: parent.height
                    width: height + (parent.width - height) * volumeSliderArea.progress
                    radius: parent.radius
                    color: Audio.muted ? Visual.onSurfaceVariant : Visual.primary

                    Behavior on width {
                        enabled: !volumeSliderArea.pressed
                        NumberAnimation { duration: 70; easing.type: Easing.OutQuad }
                    }

                    // Subtle tactile cap dot inside the right end of the fill
                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: Scaling.px(6)
                        anchors.verticalCenter: parent.verticalCenter
                        width: Scaling.px(6)
                        height: Scaling.px(6)
                        radius: width / 2
                        color: Audio.muted ? Visual.background : Visual.textOnPrimary
                    }
                }

                MouseArea {
                    id: volumeSliderArea
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    property real progress: Audio.currentVolume

                    Connections {
                        target: Audio
                        function onVolumeChanged(newValue) {
                            if (!volumeSliderArea.pressed) {
                                volumeSliderArea.progress = newValue
                            }
                        }
                    }

                    function updateProgress(mouseX) {
                        const minOffset = height / 2
                        const usableWidth = width - height
                        progress = Math.max(0, Math.min(1, (mouseX - minOffset) / usableWidth))

                        if (Audio.sink?.ready && Audio.sink?.audio) {
                            Audio.sink.audio.volume = progress
                        }
                    }

                    onPressed: (mouse) => updateProgress(mouse.x)
                    onPositionChanged: (mouse) => { if (pressed) updateProgress(mouse.x) }
                }
            }

            Text {
                text: Math.round(Audio.currentVolume * 100) + "%"
                font { family: Visual.fontFamily; pixelSize: Scaling.sp(13); weight: Font.Medium }
                color: Audio.muted ? Visual.onSurfaceVariant : Visual.onSurface
                Layout.preferredWidth: Scaling.px(42)
                horizontalAlignment: Text.AlignRight
                Layout.alignment: Qt.AlignVCenter
            }
        }

        // Brightness Row
        RowLayout {
            Layout.fillWidth: true
            spacing: Scaling.px(12)

            Text {
                text: "☀"
                font { family: "Symbols Nerd Font"; pixelSize: Scaling.sp(25) }
                color: Visual.tertiary
                Layout.preferredWidth: Scaling.px(22)
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                id: brightnessSlider
                Layout.fillWidth: true
                implicitHeight: Scaling.px(18)
                radius: height / 2
                color: Visual.background
                border.width: 1
                border.color: Qt.alpha(Visual.outlineVariant, 0.45)

                Process { id: brightnessProc }

                Rectangle {
                    height: parent.height
                    width: height + (parent.width - height) * brightnessSliderArea.progress
                    radius: parent.radius
                    color: Visual.primary

                    Behavior on width {
                        enabled: !brightnessSliderArea.pressed
                        NumberAnimation { duration: 70; easing.type: Easing.OutQuad }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: Scaling.px(6)
                        anchors.verticalCenter: parent.verticalCenter
                        width: Scaling.px(6)
                        height: Scaling.px(6)
                        radius: width / 2
                        color: Visual.textOnPrimary
                    }
                }

                MouseArea {
                    id: brightnessSliderArea
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    property real progress: Brightness.currentBrightness

                    Binding {
                        target: Brightness
                        property: "paused"
                        value: brightnessSliderArea.pressed
                    }

                    Connections {
                        target: Brightness
                        function onBrightnessChanged(newValue) {
                            if (!brightnessSliderArea.pressed) {
                                brightnessSliderArea.progress = newValue
                            }
                        }
                    }

                    function applyBrightness() {
                        const percent = Math.round(progress * 100) + "%"
                        brightnessProc.exec(["brightnessctl", "s", percent])
                    }

                    function updateProgress(mouseX) {
                        const minOffset = height / 2
                        const usableWidth = width - height
                        progress = Math.max(0, Math.min(1, (mouseX - minOffset) / usableWidth))

                        if (!brightnessProc.running) {
                            applyBrightness()
                        }
                    }

                    onPressed: (mouse) => updateProgress(mouse.x)
                    onPositionChanged: (mouse) => { if (pressed) updateProgress(mouse.x) }
                    onReleased: applyBrightness()
                }
            }

            Text {
                text: Math.round(Brightness.currentBrightness * 100) + "%"
                font { family: Visual.fontFamily; pixelSize: Scaling.sp(13); weight: Font.Medium }
                color: Visual.onSurface
                Layout.preferredWidth: Scaling.px(42)
                horizontalAlignment: Text.AlignRight
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}

