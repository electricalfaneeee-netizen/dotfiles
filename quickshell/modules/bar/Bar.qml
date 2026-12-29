import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: root
        anchors.left: true
        anchors.right: true
        anchors.top: true

        implicitHeight: Scaling.px(72)
        color: "transparent"

        Rectangle {
            id: barFrame
            anchors.fill: parent
            bottomLeftRadius: Scaling.px(24)
            bottomRightRadius: PanelState.isOpen ? 0 : Scaling.px(24)

            color: Qt.alpha(Visual.surfaceContainerLow, 0.88)

            Behavior on bottomRightRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            // M3 tertiaryContainer inner hairline
            Rectangle {
                anchors.fill: parent
                anchors.margins: Scaling.px(4)
                bottomLeftRadius: Scaling.px(20)
                bottomRightRadius: PanelState.isOpen ? 0 : Scaling.px(20)
                color: "transparent"
                border.width: 1
                border.color: Qt.alpha(Visual.tertiaryContainer, 0.75)

                Behavior on bottomRightRadius {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
            }

            Time {}

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Scaling.px(20)
                anchors.rightMargin: Scaling.px(18)
                spacing: Scaling.px(14)

                Workspaces {}
                Item { Layout.fillWidth: true }
                SysInfo {}
                MenuButton {}
            }
        }
    }
}

