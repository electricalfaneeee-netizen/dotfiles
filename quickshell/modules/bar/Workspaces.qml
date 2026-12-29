import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

Repeater {
    model: 10

    Rectangle {
        id: workspace
        property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
        property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)

        Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
        implicitHeight: Scaling.px(30)
        implicitWidth: isActive ? Scaling.px(150) : (ws ? Scaling.px(50) : Scaling.px(30))
        radius: height / 2

        color: isActive ? Visual.primaryContainer : (ws ? Visual.surfaceContainer : Qt.alpha(Visual.background, 0.65))
        border.width: isActive ? 1.5 : 1
        border.color: isActive ? Visual.tertiary : (ws ? Visual.tertiaryContainer : Qt.alpha(Visual.outlineVariant, 0.5))

        Behavior on implicitWidth { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }

        Row {
            anchors.centerIn: parent
            spacing: Scaling.px(8)
            visible: isActive

            Rectangle {
                width: Scaling.px(6)
                height: Scaling.px(6)
                rotation: 45
                color: Visual.tertiary
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: (index + 1).toString().padStart(2, '0')
                color: Visual.textOnPrimaryContainer
                font { family: Visual.fontFamily; pixelSize: Scaling.sp(13); bold: true; letterSpacing: 2 }
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Rectangle {
            anchors.centerIn: parent
            width: Scaling.px(5)
            height: Scaling.px(5)
            radius: width / 2
            color: Visual.tertiary
            visible: !isActive && ws !== undefined
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${index + 1} })`)
        }
    }
}

