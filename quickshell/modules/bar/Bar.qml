import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: bar
    anchors.left: true
    anchors.right: true
    anchors.top: true

    implicitHeight: Scaling.px(64)
    color: "transparent"

    Rectangle {
        id: barFrame
        anchors.fill: parent
        bottomLeftRadius: Scaling.px(22)
        bottomRightRadius: PanelState.isOpen ? 0 : Scaling.px(22)
        color: Qt.alpha(Visual.surfaceContainerLow, 0.90)
        border.width: 1
        border.color: Qt.alpha(Visual.outlineVariant, 0.55)

        Behavior on bottomRightRadius {
            NumberAnimation { duration: 200; easing.type: Easing.OutQuart }
        }

        // Perfectly centered two-tone clock
        Time {}

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Scaling.px(18)
            anchors.rightMargin: Scaling.px(16)
            spacing: Scaling.px(10)

            Workspaces {}

            // Subtle vertical hairline separator
            Rectangle {
                visible: windowInfo.activeWindow !== ""
                Layout.preferredWidth: 1
                Layout.preferredHeight: Scaling.px(20)
                Layout.leftMargin: Scaling.px(4)
                Layout.rightMargin: Scaling.px(2)
                color: Qt.alpha(Visual.outlineVariant, 0.6)
            }

	    WindowInfo {
		id: windowInfo
	    }

            Item { Layout.fillWidth: true }

	    WallpaperButton {}
            SysInfo {}
            MenuButton {}
        }
    }
}

