import "../../theme"
import "../../services"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    Layout.fillWidth: true
    implicitHeight: Scaling.px(118)
    radius: Scaling.px(14)
    color: Visual.surfaceContainer
    border.width: 1
    border.color: Visual.tertiaryContainer

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Scaling.px(15)
        spacing: Scaling.px(5)

        RowLayout {
            Layout.fillWidth: true
	    Layout.rightMargin: 5
            spacing: Scaling.px(10)

            Text {
                text: Audio.muted ? "" : ""
                font.pixelSize: Scaling.sp(15)
                color: Audio.muted ? Visual.error : Visual.tertiary
                Layout.preferredWidth: Scaling.px(24)
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                id: volumeSlider
                Layout.fillWidth: true
                implicitHeight: Scaling.px(20)
                radius: height / 2
                color: Visual.background
                border.width: 1
                border.color: Visual.outlineVariant

                Rectangle {
                    height: parent.height
                    width: height + (parent.width - height) * volumeSliderArea.progress
                    radius: parent.radius
                    color: Audio.muted ? Visual.onSurfaceVariant : Visual.primary

                    Behavior on width {
                        enabled: !volumeSliderArea.pressed
                        NumberAnimation { duration: 60 }
                    }
                }

                MouseArea {
                    id: volumeSliderArea
                    anchors.fill: parent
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
		text: " " + Math.round(Audio.currentVolume * 100) + "%"
                font.pixelSize: Scaling.sp(15)
                color: Audio.muted ? Visual.onSurfaceVariant : Visual.tertiary
                Layout.preferredWidth: Scaling.px(24)
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignVCenter
	    }
        }

        RowLayout {
            Layout.fillWidth: true
	    Layout.rightMargin: 5
            spacing: Scaling.px(10)

            Text {
                text: "☀"
                font.pixelSize: Scaling.sp(20)
                color: Visual.tertiary
                Layout.preferredWidth: Scaling.px(24)
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                id: brightnessSlider
                Layout.fillWidth: true
                implicitHeight: Scaling.px(20)
                radius: height / 2
                color: Visual.background
                border.width: 1
                border.color: Visual.outlineVariant

                Process { id: brightnessProc }

                Rectangle {
                    height: parent.height
                    width: height + (parent.width - height) * brightnessSliderArea.progress
                    radius: parent.radius
                    color: Visual.primary

                    Behavior on width {
                        enabled: !brightnessSliderArea.pressed
                        NumberAnimation { duration: 60 }
                    }
                }

                MouseArea {
                    id: brightnessSliderArea
                    anchors.fill: parent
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
		text: " " + Math.round(Brightness.currentBrightness * 100) + "%"
                font.pixelSize: Scaling.sp(15)
                color: Visual.tertiary
                Layout.preferredWidth: Scaling.px(24)
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignVCenter
	    }
        }
    }
}

