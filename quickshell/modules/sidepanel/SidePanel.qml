import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: sidePanelWindow
    exclusionMode: ExclusionMode.Ignore
    visible: panelContent.x < implicitWidth

    implicitHeight: screen.height - Scaling.px(63)
    implicitWidth: Scaling.px(440)
    color: "transparent"

    anchors {
        bottom: true
        right: true
    }

    mask: Region { item: panelContent }

    Rectangle {
        id: panelContent
        implicitWidth: parent.width
        implicitHeight: parent.height
        bottomLeftRadius: Scaling.px(22)
        color: Qt.alpha(Visual.surfaceContainerLow, 0.90)
        border.width: 1
        border.color: Qt.alpha(Visual.outlineVariant, 0.55)
        clip: true

        // Top seam mask so Bar & SidePanel fuse into one continuous surface
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 1
            height: 2
            color: Qt.alpha(Visual.surfaceContainerLow, 0.90)
            z: 2
        }

        states: [
            State { name: "closed"; when: !PanelState.isOpen; PropertyChanges { target: panelContent; x: Scaling.px(440) } },
            State { name: "open";   when: PanelState.isOpen;  PropertyChanges { target: panelContent; x: 0 } }
        ]

        transitions: [
            Transition { from: "closed"; to: "open"; NumberAnimation { property: "x"; duration: 250; easing.type: Easing.OutQuart } },
            Transition { from: "open"; to: "closed"; NumberAnimation { property: "x"; duration: 220; easing.type: Easing.OutQuart } }
        ]

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Scaling.px(24)
            spacing: Scaling.px(16)

            Sliders {}
            Item { Layout.fillHeight: true }
            PowerRow {}
        }
    }
}

