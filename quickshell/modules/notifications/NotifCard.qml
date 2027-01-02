import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: card

    property var notifData: null
    property bool isPopup: false

    signal dismissed()
    signal actionTriggered(string identifier)

    readonly property bool isCritical: (notifData?.urgency ?? 1) === 2
    readonly property string imgSource: notifData?.image ?? ""
    readonly property string iconSource: notifData?.appIcon ?? ""
    readonly property string appNameText: notifData?.appName ?? ""
    readonly property string summaryText: notifData?.summary ?? ""
    readonly property string bodyText: notifData?.body ?? ""
    readonly property var actionList: notifData?.actions ?? []

    readonly property bool hasVisual: imgSource.length > 0 || iconSource.length > 0

    implicitWidth: isPopup ? Scaling.px(348) : (parent ? parent.width : Scaling.px(392))
    implicitHeight: contentCol.implicitHeight + Scaling.px(24)
    radius: Scaling.px(14)

    color: isPopup
           ? Qt.alpha(Visual.surfaceContainerLow, 0.94)
           : Visual.surfaceContainer

    border.width: 1
    border.color: {
        if (card.isCritical) return Qt.alpha(Visual.error, 0.80)
        if (cardHover.hovered) return Qt.alpha(Visual.tertiary, 0.65)
        return Qt.alpha(Visual.outlineVariant, 0.50)
    }

    Behavior on border.color { ColorAnimation { duration: 150 } }
    Behavior on color { ColorAnimation { duration: 150 } }

    HoverHandler {
        id: cardHover
    }

    ColumnLayout {
        id: contentCol
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: Scaling.px(12)
        }
        spacing: Scaling.px(8)

        RowLayout {
            Layout.fillWidth: true
            spacing: Scaling.px(12)
            Layout.alignment: Qt.AlignTop

            ClippingRectangle {
                visible: card.hasVisual
                Layout.preferredWidth: Scaling.px(42)
                Layout.preferredHeight: Scaling.px(42)
                Layout.alignment: Qt.AlignTop
                radius: Scaling.px(10)
                color: Visual.surfaceContainerHigh

                Image {
                    anchors.fill: parent
                    source: card.imgSource.length > 0
                            ? Qt.resolvedUrl(card.imgSource)
                            : (card.iconSource.length > 0 ? card.iconSource : "")
                    fillMode: Image.PreserveAspectCrop
                    sourceSize {
                        width: Scaling.px(96)
                        height: Scaling.px(96)
                    }
                    asynchronous: true
                    cache: true
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Scaling.px(2)

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Scaling.px(8)

                    Rectangle {
                        visible: card.isCritical
                        width: Scaling.px(6)
                        height: Scaling.px(6)
                        radius: width / 2
                        color: Visual.error
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Text {
                        Layout.fillWidth: true
                        text: card.appNameText.toUpperCase()
                        elide: Text.ElideRight
                        color: card.isCritical ? Visual.error : Visual.tertiary
                        font {
                            family: Visual.fontFamily
                            pixelSize: Scaling.sp(10)
                            bold: true
                            letterSpacing: 1.4
                        }
                    }

                    Item {
                        Layout.preferredWidth: Scaling.px(20)
                        Layout.preferredHeight: Scaling.px(20)
                        opacity: (cardHover.hovered || card.isPopup) ? 1.0 : 0.45
                        Behavior on opacity { NumberAnimation { duration: 140 } }

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: closeMouse.containsMouse ? Visual.error : Visual.onSurfaceVariant
                            font {
                                family: Visual.fontFamily
                                pixelSize: Scaling.sp(11)
                                weight: Font.Medium
                            }
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: card.dismissed()
                        }
                    }
                }

                Text {
                    visible: card.summaryText.length > 0
                    Layout.fillWidth: true
                    text: card.summaryText
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    color: Visual.onSurface
                    font {
                        family: Visual.fontFamily
                        pixelSize: Scaling.sp(13)
                        weight: Font.DemiBold
                    }
                }

                Text {
                    visible: card.bodyText.length > 0
                    Layout.fillWidth: true
                    text: card.bodyText
                    wrapMode: Text.WordWrap
                    elide: Text.ElideRight
                    maximumLineCount: card.isPopup ? 2 : 4
                    textFormat: Text.StyledText
                    color: Visual.onSurfaceVariant
                    font {
                        family: Visual.fontFamily
                        pixelSize: Scaling.sp(12)
                    }
                }
            }
        }

        RowLayout {
            visible: card.actionList.length > 0
            Layout.fillWidth: true
            spacing: Scaling.px(8)

            Repeater {
                model: card.actionList

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: Scaling.px(28)
                    radius: Scaling.px(8)
                    color: actionMouse.containsMouse
                           ? Visual.primaryContainer
                           : Visual.surfaceContainerHigh
                    border.width: 1
                    border.color: actionMouse.containsMouse
                                  ? Qt.alpha(Visual.tertiary, 0.70)
                                  : Qt.alpha(Visual.outlineVariant, 0.45)

                    Behavior on color { ColorAnimation { duration: 140 } }
                    Behavior on border.color { ColorAnimation { duration: 140 } }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.text ?? ""
                        elide: Text.ElideRight
                        color: actionMouse.containsMouse
                               ? Visual.textOnPrimaryContainer
                               : Visual.onSurface
                        font {
                            family: Visual.fontFamily
                            pixelSize: Scaling.sp(11)
                            weight: Font.Medium
                        }
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.actionTriggered(modelData.identifier ?? "")
                    }
                }
            }
        }
    }
}

