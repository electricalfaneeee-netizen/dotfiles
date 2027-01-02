import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: popupWindow

    anchors {
        top: true
	bottom: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    visible: true
    color: "transparent"

    readonly property bool hasPopups: Notifications.popups.count > 0
    readonly property bool hiddenByPanel: PanelState.isOpen

    implicitWidth: Scaling.px(388)

    Item { id: emptyMask; width: 0; height: 0 }
    mask: Region {
        item: (popupWindow.hasPopups && !popupWindow.hiddenByPanel) ? popupList : emptyMask
    }

    Connections {
        target: PanelState
        function onIsOpenChanged() {
            if (PanelState.isOpen && Notifications.popups.count > 0) {
                Notifications.clearPopups()
            }
        }
    }

    ListView {
        id: popupList
        width: Scaling.px(348)
        height: Math.min(popupWindow.implicitHeight, contentHeight)
        anchors.top: parent.top
        anchors.right: parent.right
	anchors.topMargin: Scaling.px(70)
	anchors.rightMargin: Scaling.px(40)
        spacing: Scaling.px(10)
        interactive: false
        model: Notifications.popups

        transform: Translate {
            id: panelShift
            x: popupWindow.hiddenByPanel ? Scaling.px(420) : 0
            Behavior on x {
                NumberAnimation {
                    duration: popupWindow.hiddenByPanel ? 240 : 320
                    easing.type: popupWindow.hiddenByPanel ? Easing.InCubic : Easing.OutQuart
                }
            }
        }

        opacity: popupWindow.hiddenByPanel ? 0.0 : 1.0
        Behavior on opacity {
            NumberAnimation {
                duration: popupWindow.hiddenByPanel ? 180 : 240
                easing.type: Easing.OutCubic
            }
        }

        add: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
                NumberAnimation { property: "x"; from: Scaling.px(110); to: 0; duration: 340; easing.type: Easing.OutQuart }
            }
        }

        displaced: Transition {
            NumberAnimation { properties: "y"; duration: 280; easing.type: Easing.OutQuart }
        }

        remove: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 220; easing.type: Easing.InCubic }
                NumberAnimation { property: "x"; from: 0; to: Scaling.px(110); duration: 260; easing.type: Easing.InCubic }
            }
        }

        delegate: NotifCard {
            id: cardDelegate

            width: popupList.width
            isPopup: true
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

            readonly property int timeoutMs: {
                const raw = model.expireTimeout ?? 0
                return raw > 0 ? Math.round(raw * 1000) : 5000
            }

            Timer {
                interval: cardDelegate.timeoutMs
                running: (model.urgency ?? 1) !== 2
                         && !hoverTracker.hovered
                         && popupWindow.hasPopups
                         && !popupWindow.hiddenByPanel
                onTriggered: Notifications.dismissPopup(model.notifId)
            }

            HoverHandler { id: hoverTracker }

            onDismissed: Notifications.dismissPopup(model.notifId)
            onActionTriggered: (identifier) => {
                Notifications.invokeAction(model.notifId, identifier)
            }
        }
    }
}

