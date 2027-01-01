import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: popupWindow

    anchors {
        top: true
        right: true
    }
    margins {
        top: Scaling.px(70)
        right: Scaling.px(40)
    }

    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    focusable: false
    visible: true
    color: "transparent"

    readonly property bool hasPopups: Notifications.popups.count > 0
    readonly property bool hiddenByPanel: PanelState.isOpen

    implicitWidth: Scaling.px(364)
    implicitHeight: Math.max(1, Math.min(screen.height - Scaling.px(120), popupCol.implicitHeight + Scaling.px(16)))

    Item { id: emptyMask; width: 0; height: 0 }
    mask: Region {
        item: (popupWindow.hasPopups && !popupWindow.hiddenByPanel) ? popupCol : emptyMask
    }

    Connections {
        target: PanelState
        function onIsOpenChanged() {
            if (PanelState.isOpen && Notifications.popups.count > 0) {
                Notifications.clearPopups()
            }
        }
    }

    ColumnLayout {
        id: popupCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Scaling.px(10)
        visible: popupWindow.hasPopups && !popupWindow.hiddenByPanel

        Repeater {
            model: Notifications.popups

            delegate: NotifCard {
                id: cardDelegate

                Layout.fillWidth: true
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
                             && popupWindow.visible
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
}

