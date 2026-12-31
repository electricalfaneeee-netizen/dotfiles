import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: sidePanelWindow
    exclusionMode: ExclusionMode.Ignore
    visible: true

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
        width: parent.width
        anchors.top: parent.top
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
            height: 1
            color: Qt.alpha(Visual.surfaceContainerLow, 0.90)
            z: 2
        }

        states: [
            State {
                name: "closed"
                when: !PanelState.isOpen
                PropertyChanges { target: panelContent; height: 0; opacity: 0.0 }
                PropertyChanges { target: profileCard; opacity: 0.0; transformY: -Scaling.px(24); scale: 0.96 }
                PropertyChanges { target: sliders; opacity: 0.0; transformY: -Scaling.px(20); scale: 0.96 }
                PropertyChanges { target: powerRow; opacity: 0.0; transformY: Scaling.px(16); scale: 0.96 }
            },
            State {
                name: "open"
                when: PanelState.isOpen
                PropertyChanges { target: panelContent; height: sidePanelWindow.height; opacity: 1.0 }
                PropertyChanges { target: profileCard; opacity: 1.0; transformY: 0; scale: 1.0 }
                PropertyChanges { target: sliders; opacity: 1.0; transformY: 0; scale: 1.0 }
                PropertyChanges { target: powerRow; opacity: 1.0; transformY: 0; scale: 1.0 }
            }
        ]

        transitions: [
            Transition {
                from: "closed"; to: "open"
                ParallelAnimation {
                    // 1. Container unrolls down from the bar like a liquid curtain
                    NumberAnimation {
                        target: panelContent
                        property: "height"
                        duration: 420
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
                    }
                    NumberAnimation {
                        target: panelContent
                        property: "opacity"
                        duration: 180
                        easing.type: Easing.OutCubic
                    }

                    // 2. ProfileCard settles first
                    SequentialAnimation {
                        PauseAnimation { duration: 60 }
                        ParallelAnimation {
                            NumberAnimation { target: profileCard; property: "opacity"; duration: 280; easing.type: Easing.OutCubic }
                            NumberAnimation { target: profileCard; property: "transformY"; duration: 380; easing.type: Easing.OutQuint }
                            NumberAnimation { target: profileCard; property: "scale"; duration: 380; easing.type: Easing.OutQuint }
                        }
                    }

                    // 3. Sliders cascade slightly behind
                    SequentialAnimation {
                        PauseAnimation { duration: 110 }
                        ParallelAnimation {
                            NumberAnimation { target: sliders; property: "opacity"; duration: 280; easing.type: Easing.OutCubic }
                            NumberAnimation { target: sliders; property: "transformY"; duration: 380; easing.type: Easing.OutQuint }
                            NumberAnimation { target: sliders; property: "scale"; duration: 380; easing.type: Easing.OutQuint }
                        }
                    }

                    // 4. PowerRow rises softly from the bottom
                    SequentialAnimation {
                        PauseAnimation { duration: 150 }
                        ParallelAnimation {
                            NumberAnimation { target: powerRow; property: "opacity"; duration: 280; easing.type: Easing.OutCubic }
                            NumberAnimation { target: powerRow; property: "transformY"; duration: 380; easing.type: Easing.OutQuint }
                            NumberAnimation { target: powerRow; property: "scale"; duration: 380; easing.type: Easing.OutQuint }
                        }
                    }
                }
            },
            Transition {
                from: "open"; to: "closed"
                ParallelAnimation {
                    // Snappy, unified retraction back into the top bar
                    NumberAnimation {
                        target: panelContent
                        property: "height"
                        duration: 280
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]
                    }
                    NumberAnimation {
                        targets: [profileCard, sliders, powerRow]
                        property: "opacity"
                        duration: 140
                        easing.type: Easing.InQuad
                    }
                    NumberAnimation {
                        target: panelContent
                        property: "opacity"
                        duration: 260
                        easing.type: Easing.InCubic
                    }
                }
            }
        ]

        // Fixed-height layout container prevents ColumnLayout from squishing widgets during the height unroll
        Item {
            width: parent.width
            height: sidePanelWindow.height

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Scaling.px(24)
                spacing: Scaling.px(16)

                ProfileCard {
                    id: profileCard
                    property real transformY: 0
                    transform: Translate { y: profileCard.transformY }
                }

                Sliders {
                    id: sliders
                    property real transformY: 0
                    transform: Translate { y: sliders.transformY }
                }

                Item { Layout.fillHeight: true }

                PowerRow {
                    id: powerRow
                    property real transformY: 0
                    transform: Translate { y: powerRow.transformY }
                }
            }
        }
    }
}

