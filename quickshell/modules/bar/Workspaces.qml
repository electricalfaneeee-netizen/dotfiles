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
        implicitHeight: Scaling.px(26)
        implicitWidth: isActive ? Scaling.px(96) : (ws ? Scaling.px(38) : Scaling.px(26))
        radius: height / 2

        color: isActive
               ? Visual.primaryContainer
               : (ws ? Visual.surfaceContainer : Qt.alpha(Visual.background, 0.55))

        border.width: 1
        border.color: isActive
                      ? Qt.alpha(Visual.tertiary, 0.75)
                      : Qt.alpha(Visual.outlineVariant, ws ? 0.55 : 0.30)

        Behavior on implicitWidth { NumberAnimation { duration: 220; easing.type: Easing.OutQuart } }
        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on border.color { ColorAnimation { duration: 150 } }

        Text {
            anchors.centerIn: parent
            opacity: isActive ? 1.0 : 0.0
            visible: opacity > 0
            text: (index + 1).toString().padStart(2, '0')
            color: Visual.textOnPrimaryContainer
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(12); bold: true; letterSpacing: 1.5 }

            Behavior on opacity { NumberAnimation { duration: 150 } }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${index + 1} })`)
        }
    }
}

