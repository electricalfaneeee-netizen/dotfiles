import "../../theme"
import "../../services/"

import "../notifications"

import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: historyRoot
    Layout.fillWidth: true
    implicitHeight: (Notifications.history.count === 0) ? Scaling.px(108) : Scaling.px(300)
    radius: Scaling.px(14)
    color: Visual.surfaceContainer
    border.width: 1
    border.color: Qt.alpha(Visual.outlineVariant, 0.5)

    // Smoothly expand/collapse the card height when history empties or fills
    Behavior on implicitHeight {
        NumberAnimation { duration: 240; easing.type: Easing.OutQuart }
    }

    RowLayout {
        id: notifHeader
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            leftMargin: Scaling.px(14)
            rightMargin: Scaling.px(12)
        }
        height: Scaling.px(42)
        spacing: Scaling.px(8)

        Text {
            text: "NOTIFICATIONS"
            color: Visual.onSurfaceVariant
            font {
                family: Visual.fontFamily
                pixelSize: Scaling.sp(11)
                bold: true
                letterSpacing: 1.5
            }
        }

        Item { Layout.fillWidth: true }

        Rectangle {
            id: clearNotifs
            Layout.preferredWidth: clearNotifsText.implicitWidth + Scaling.px(18)
            Layout.preferredHeight: Scaling.px(24)
            radius: height / 2
            color: clearNotifsArea.containsMouse ? Visual.primaryContainer : "transparent"
            border.width: 1
            border.color: clearNotifsArea.containsMouse
                          ? Qt.alpha(Visual.tertiary, 0.75)
                          : Qt.alpha(Visual.outlineVariant, 0.45)
            scale: clearNotifsArea.pressed ? 0.94 : 1.0
	    opacity: Notifications.history.count > 0 ? 1.0 : 0.4

            Behavior on color { ColorAnimation { duration: 150 } }
            Behavior on border.color { ColorAnimation { duration: 150 } }
            Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

            Text {
                id: clearNotifsText
                anchors.centerIn: parent
                text: "CLEAR ALL"
                color: clearNotifsArea.containsMouse
                       ? Visual.textOnPrimaryContainer
                       : Visual.onSurfaceVariant
                font {
                    family: Visual.fontFamily
                    pixelSize: Scaling.sp(10)
                    bold: true
                    letterSpacing: 1.2
                }
            }

            MouseArea {
                id: clearNotifsArea
                anchors.fill: parent
		enabled: Notifications.history.count > 0
                hoverEnabled: true
                cursorShape: Notifications.history.count > 0 ? Qt.PointingHandCursor : ""
                onClicked: Notifications.clearNotifs()
            }
        }
    }

    Rectangle {
        anchors {
            top: notifHeader.bottom
            left: parent.left
            right: parent.right
            leftMargin: Scaling.px(12)
            rightMargin: Scaling.px(12)
        }
        height: 1
        color: Qt.alpha(Visual.outlineVariant, 0.35)
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: notifHeader.height / 2
        text: "No Notifications"
        opacity: Notifications.history.count === 0 ? 1.0 : 0.0
        visible: opacity > 0.01
        color: Visual.outline
        font {
            family: Visual.fontFamily
            pixelSize: Scaling.sp(12)
            weight: Font.Medium
            letterSpacing: 0.6
        }

        Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }

    ListView {
        id: notifList
        anchors {
            top: notifHeader.bottom
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: Scaling.px(12)
        }
        spacing: Scaling.px(8)
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        add: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 220; easing.type: Easing.OutCubic }
                NumberAnimation { property: "x"; from: Scaling.px(56); to: 0; duration: 300; easing.type: Easing.OutQuart }
            }
        }

        displaced: Transition {
            NumberAnimation { properties: "y"; duration: 260; easing.type: Easing.OutQuart }
        }

        remove: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 200; easing.type: Easing.InCubic }
                NumberAnimation { property: "x"; from: 0; to: Scaling.px(96); duration: 240; easing.type: Easing.InCubic }
            }
        }

        ScrollBar.vertical: ScrollBar {
            id: vbar
	    visible: Notifications.history.count > 0
            policy: ScrollBar.AsNeeded
            padding: Scaling.px(2)
            contentItem: Rectangle {
                implicitWidth: (vbar.hovered || vbar.pressed) ? Scaling.px(8) : Scaling.px(6)
                radius: width / 2

                color: vbar.pressed ? Visual.primary :
                       vbar.hovered ? Visual.onSurfaceVariant :
                                      Visual.outline

                opacity: (vbar.active || vbar.hovered || vbar.pressed) ? 1.0 : 0.45

                Behavior on implicitWidth { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
                Behavior on opacity { NumberAnimation { duration: 150 } }
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            background: Rectangle {
                implicitWidth: Scaling.px(8)
                radius: width / 2
                color: Qt.alpha(Visual.surfaceContainerHigh, 0.5)
                opacity: (vbar.hovered || vbar.pressed) ? 1.0 : 0.0

                Behavior on opacity { NumberAnimation { duration: 150 } }
            }
        }

        model: Notifications.history
        delegate: NotifCard {
            width: notifList.width
            isPopup: false
            notifData: ({
                id: model.notifId,
                image: model.image,
                appIcon: model.appIcon,
                appName: model.appName,
                summary: model.summary,
                body: model.body,
                urgency: model.urgency,
                expireTimeout: model.expireTimeout,
                actions: model.actionsJson ? JSON.parse(model.actionsJson) : []
            })

            onDismissed: Notifications.removeFromHistory(model.notifId)
            onActionTriggered: (identifier) => {
                Notifications.invokeAction(model.notifId, identifier)
            }
        }
    }
}

