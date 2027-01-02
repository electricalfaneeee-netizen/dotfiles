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

    readonly property real barHeight: Scaling.px(64)
    readonly property real panelWidth: Scaling.px(440)
    readonly property real cornerRadius: Scaling.px(22)
    readonly property int radiusDuration: 140
    readonly property int panelCloseDuration: 240

    implicitHeight: Math.max(1, screen.height - barHeight)
    implicitWidth: panelWidth + cornerRadius
    color: "transparent"

    anchors {
        bottom: true
        right: true
    }

    mask: Region { item: panelContainer }

    Item {
        id: panelContainer
        anchors.top: parent.top
        anchors.right: parent.right
        width: sidePanelWindow.implicitWidth
        height: 0
        opacity: 0.0
        clip: true

        Canvas {
            id: panelCanvas
            anchors.fill: parent
            renderTarget: Canvas.FramebufferObject

            property color fillColor: Qt.alpha(Visual.surfaceContainerLow, 0.90)
            property color strokeColor: Qt.alpha(Visual.outlineVariant, 0.55)
            property real rBase: sidePanelWindow.cornerRadius

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onRBaseChanged: requestPaint()
            onFillColorChanged: requestPaint()
            onStrokeColorChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);

                var w = width;
                var h = height;
                if (h <= 0.5 || w <= 0.5) return;

                var r = Math.min(rBase, h * 0.5, w * 0.25);

                // 1. Fill unified polygon (concave top-left + convex bottom-left)
                ctx.beginPath();
                ctx.moveTo(0, 0);
                ctx.lineTo(w, 0);
                ctx.lineTo(w, h);
                ctx.lineTo(r * 2, h);
                ctx.arcTo(r, h, r, h - r, r);
                ctx.lineTo(r, r);
                ctx.arcTo(r, 0, 0, 0, r);
                ctx.closePath();
                ctx.fillStyle = fillColor;
                ctx.fill();

                // 2. Stroke ONLY exposed outer edges (top seam & right screen edge stay unstroked)
                ctx.beginPath();
                ctx.moveTo(0, 0.5);
                ctx.arcTo(r + 0.5, 0.5, r + 0.5, r, r);
                ctx.lineTo(r + 0.5, Math.max(r, h - r));
                ctx.arcTo(r + 0.5, h - 0.5, r * 2, h - 0.5, r);
                ctx.lineTo(w, h - 0.5);
                ctx.lineWidth = 1;
                ctx.strokeStyle = strokeColor;
                ctx.stroke();
            }
        }

        states: [
            State {
                name: "closed"
                when: !PanelState.isOpen
                PropertyChanges { target: panelContainer; height: 0; opacity: 0.0 }
                PropertyChanges { target: profileCard; opacity: 0.0; transformY: -Scaling.px(24); scale: 0.96 }
		PropertyChanges { target: notifHistory; opacity: 0.0; transformY: -Scaling.px(22); scale: 0.96}
                PropertyChanges { target: sliders; opacity: 0.0; transformY: -Scaling.px(20); scale: 0.96 }
                PropertyChanges { target: powerRow; opacity: 0.0; transformY: Scaling.px(16); scale: 0.96 }
            },
            State {
                name: "open"
                when: PanelState.isOpen
                PropertyChanges { target: panelContainer; height: sidePanelWindow.height; opacity: 1.0 }
                PropertyChanges { target: profileCard; opacity: 1.0; transformY: 0; scale: 1.0 }
                PropertyChanges { target: notifHistory; opacity: 1.0; transformY: 0; scale: 1.0 }
                PropertyChanges { target: sliders; opacity: 1.0; transformY: 0; scale: 1.0 }
                PropertyChanges { target: powerRow; opacity: 1.0; transformY: 0; scale: 1.0 }
            }
        ]

        transitions: [
            // Open: Wait for Bar's rightRadius to finish flattening (140ms), THEN unroll SidePanel
            Transition {
                from: "closed"; to: "open"
                SequentialAnimation {
                    PauseAnimation { duration: sidePanelWindow.radiusDuration }
                    ParallelAnimation {
                        NumberAnimation {
                            target: panelContainer
                            property: "height"
                            duration: 360
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
                        }
                        NumberAnimation {
                            target: panelContainer
                            property: "opacity"
                            duration: 140
                            easing.type: Easing.OutCubic
                        }

                        SequentialAnimation {
                            PauseAnimation { duration: 50 }
                            ParallelAnimation {
                                NumberAnimation { target: profileCard; property: "opacity"; duration: 260; easing.type: Easing.OutCubic }
                                NumberAnimation { target: profileCard; property: "transformY"; duration: 340; easing.type: Easing.OutQuint }
                                NumberAnimation { target: profileCard; property: "scale"; duration: 340; easing.type: Easing.OutQuint }
                            }
                        }

			SequentialAnimation {
			    PauseAnimation { duration: 75 }
			    ParallelAnimation {
                                NumberAnimation { target: notifHistory; property: "opacity"; duration: 260; easing.type: Easing.OutCubic }
                                NumberAnimation { target: notifHistory; property: "transformY"; duration: 340; easing.type: Easing.OutQuint }
                                NumberAnimation { target: notifHistory; property: "scale"; duration: 340; easing.type: Easing.OutQuint }
			    }
			}

                        SequentialAnimation {
                            PauseAnimation { duration: 95 }
                            ParallelAnimation {
                                NumberAnimation { target: sliders; property: "opacity"; duration: 260; easing.type: Easing.OutCubic }
                                NumberAnimation { target: sliders; property: "transformY"; duration: 340; easing.type: Easing.OutQuint }
                                NumberAnimation { target: sliders; property: "scale"; duration: 340; easing.type: Easing.OutQuint }
                            }
                        }

                        SequentialAnimation {
                            PauseAnimation { duration: 135 }
                            ParallelAnimation {
                                NumberAnimation { target: powerRow; property: "opacity"; duration: 260; easing.type: Easing.OutCubic }
                                NumberAnimation { target: powerRow; property: "transformY"; duration: 340; easing.type: Easing.OutQuint }
                                NumberAnimation { target: powerRow; property: "scale"; duration: 340; easing.type: Easing.OutQuint }
                            }
                        }
                    }
                }
            },

            Transition {
                from: "open"; to: "closed"
                ParallelAnimation {
                    NumberAnimation {
                        target: panelContainer
                        property: "height"
                        duration: sidePanelWindow.panelCloseDuration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]
                    }
                    NumberAnimation {
                        targets: [profileCard, notifHistory, sliders, powerRow]
                        property: "opacity"
                        duration: 120
                        easing.type: Easing.InQuad
                    }
                    NumberAnimation {
                        target: panelContainer
                        property: "opacity"
                        duration: sidePanelWindow.panelCloseDuration
                        easing.type: Easing.InCubic
                    }
                }
            }
        ]

        // Fixed-size stage aligned to the 440px panel body (to the right of the concave fillet)
        Item {
            anchors.top: parent.top
            anchors.right: parent.right
            width: sidePanelWindow.panelWidth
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

		NotifHistory {
		    id: notifHistory
		    property real transformY: 0
		    transform: Translate { y: notifHistory.transformY }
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

