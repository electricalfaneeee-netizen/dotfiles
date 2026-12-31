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
    implicitWidth: activeWindow.length > 0 ? contentRow.implicitWidth : 0

    Timer {
        interval: 100
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: windowProc.running = true
    }

    Process {
        id: windowProc
        command: [
            "sh", "-c",
            "hyprctl activewindow -j | jq -r 'if .address then \"\\(if .floating then \"Floating\" else \"Tiled\" end)|\\(.title // \"\")\" else \"NONE\" end'"
        ]
        stdout: SplitParser {
            onRead: data => {
                const line = data ? data.trim() : ""
                if (!line || line === "NONE") {
                    windowInfo.activeWindow = ""
                    windowInfo.currentLayout = ""
                } else {
                    const sep = line.indexOf("|")
                    windowInfo.currentLayout = line.slice(0, sep)
                    windowInfo.activeWindow = line.slice(sep + 1)
                }
            }
        }
    }
    RowLayout {
        id: contentRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: Scaling.px(10)

        Rectangle {
            visible: windowInfo.currentLayout !== ""
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: Scaling.px(22)
            implicitWidth: layoutBadgeText.implicitWidth + Scaling.px(12)
            radius: Scaling.px(7)
            color: Qt.alpha(Visual.surfaceContainer, 0.85)
            border.width: 1
            border.color: Qt.alpha(Visual.outlineVariant, 0.45)

            Text {
                id: layoutBadgeText
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 1
		anchors.verticalCenterOffset: 1.5
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                text: windowInfo.currentLayout.toUpperCase()
                color: Visual.tertiary
                font {
                    family: Visual.fontFamily
                    pixelSize: Scaling.sp(10)
                    bold: true
                    letterSpacing: 1.0
                }
            }
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            Layout.maximumWidth: Scaling.px(250)
            verticalAlignment: Text.AlignVCenter
            text: windowInfo.activeWindow
            elide: Text.ElideRight
            color: Visual.onSurface
            font {
                family: Visual.fontFamily
                pixelSize: Scaling.sp(13)
                weight: Font.Medium
            }
        }
    }
}

