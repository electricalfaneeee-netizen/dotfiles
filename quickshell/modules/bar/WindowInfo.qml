import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Item {
    id: windowInfo

    property string activeWindow: ""
    property string currentLayout: ""

    visible: opacity > 0
    opacity: activeWindow.length > 0 ? 1.0 : 0.0
    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    Layout.preferredHeight: Scaling.px(32)
    Layout.maximumWidth: Scaling.px(340)
    implicitWidth: contentRow.implicitWidth

    Process {
        id: activeWindowProc
        command: ["sh", "-c", "hyprctl activewindow -j | jq -r '.title // empty'"]
        running: true
        onRunningChanged: if (!running) running = true

        stdout: SplitParser {
            onRead: data => {
                if (data && data.trim()) {
                    windowInfo.activeWindow = data.trim()
                } else {
                    windowInfo.activeWindow = ""
                }
            }
        }
    }

    Process {
        id: layoutProc
        command: ["sh", "-c", "hyprctl activewindow -j | jq -r 'if .floating then \"Floating\" else \"Tiled\" end'"]
        running: true
        onRunningChanged: if (!running) running = true

        stdout: SplitParser {
            onRead: data => {
                if (data && data.trim()) {
                    windowInfo.currentLayout = data.trim()
                } else {
                    windowInfo.currentLayout = ""
                }
            }
        }
    }

    RowLayout {
        id: contentRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: Scaling.px(10)

        // Compact Tiled / Floating mode badge
        Rectangle {
            visible: windowInfo.currentLayout !== ""
            implicitHeight: Scaling.px(22)
            implicitWidth: layoutBadgeText.implicitWidth + Scaling.px(12)
            radius: Scaling.px(7)
            color: Qt.alpha(Visual.surfaceContainer, 0.85)
            border.width: 1
            border.color: Qt.alpha(Visual.outlineVariant, 0.45)

            Text {
                id: layoutBadgeText
		leftPadding: Scaling.px(2)
		topPadding: Scaling.px(2)
                anchors.centerIn: parent
                text: windowInfo.currentLayout.toUpperCase()
                color: Visual.tertiary
                font { family: Visual.fontFamily; pixelSize: Scaling.sp(10); bold: true; letterSpacing: 1.0 }
            }
        }

        // Smoothly elided window title
        Text {
            Layout.maximumWidth: Scaling.px(250)
            text: windowInfo.activeWindow
            elide: Text.ElideRight
            color: Visual.onSurface
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(13); weight: Font.Medium }
        }
    }
}

