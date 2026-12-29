import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: sidePanelWindow
    exclusionMode: ExclusionMode.Ignore

    visible: true

    implicitHeight: screen.height - Scaling.px(70)
    implicitWidth: Scaling.px(500)
    color: "transparent"

    anchors {
        bottom: true
        right: true
    }

    mask: Region {
        item: panelContent
    }

    Rectangle {
        id: panelContent
        implicitWidth: parent.width
        implicitHeight: parent.height
        bottomLeftRadius: Scaling.px(24)
        color: Qt.alpha(Visual.surfaceContainerLow, 0.88)

        clip: true

        states: [
            State {
                name: "closed"
                when: !PanelState.isOpen
                PropertyChanges { target: panelContent; x: Scaling.px(500) }
            },
            State {
                name: "open"
                when: PanelState.isOpen
                PropertyChanges { target: panelContent; x: 0 }
            }
        ]

        transitions: [
            Transition {
                from: "closed"; to: "open"
                NumberAnimation { property: "x"; duration: 250; easing.type: Easing.OutQuart }
            },
            Transition {
                from: "open"; to: "closed"
                NumberAnimation { property: "x"; duration: 250; easing.type: Easing.OutQuart }
            }
        ]

        Rectangle {
            anchors.fill: parent
            anchors.margins: Scaling.px(4)
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha(Visual.tertiaryContainer, 0.75)
            bottomLeftRadius: Scaling.px(20)
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Scaling.px(40)
            spacing: Scaling.px(15)

            Sliders {}

            PowerRow {}
        }
    }
}

