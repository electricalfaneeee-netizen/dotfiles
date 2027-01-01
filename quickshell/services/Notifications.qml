pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: notif

    readonly property string notifFile: "/tmp/notifs.json"
    property var history: []
    property alias popups: popupModel
    property var liveNotifs: ({})
    property bool dnd: false

    ListModel {
        id: popupModel
    }

    Component.onCompleted: {
        const raw = notifView.text().trim()
        if (raw !== "") {
            notif.history = raw.split("\n").map(line => JSON.parse(line))
        }
    }

    NotificationServer {
        id: notifServer
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: (n) => {
            n.tracked = true

            liveNotifs[n.id] = n
            n.closed.connect(() => {
                delete liveNotifs[n.id]
                notif.dismissPopup(n.id)
            })

            const actionsSerialized = n.actions.map(a => ({
                identifier: a.identifier,
                text: a.text
            }))

            const entry = {
                id: n.id,
                image: n.image,
                appIcon: n.appIcon,
                appName: n.appName,
                summary: n.summary,
                body: n.body,
                urgency: n.urgency,
                expireTimeout: n.expireTimeout,
                actions: actionsSerialized
            }

            notif.history = [entry, ...notif.history]
            notifView.setText(notif.history.map(item => JSON.stringify(item)).join("\n"))

            if (!notif.dnd || n.urgency === 2) {
                popupModel.insert(0, {
                    notifId: n.id,
                    image: n.image,
                    appIcon: n.appIcon,
                    appName: n.appName,
                    summary: n.summary,
                    body: n.body,
                    urgency: n.urgency,
                    expireTimeout: n.expireTimeout,
                    actionsJson: JSON.stringify(actionsSerialized)
                })
            }
        }
    }

    FileView {
        id: notifView
        path: notif.notifFile
        blockLoading: true

        onLoaded: {
            const raw = text().trim()
            if (raw !== "") {
                notif.history = raw.split("\n").map(line => JSON.parse(line))
            }
        }

        onLoadFailed: {
            notifView.setText("")
        }
    }

    function dismissPopup(notifId) {
        for (let i = popupModel.count - 1; i >= 0; i--) {
            if (popupModel.get(i).notifId === notifId) {
                popupModel.remove(i)
            }
        }
    }

    function clearPopups() {
        popupModel.clear()
    }

    function clearNotifs() {
        Object.values(liveNotifs).forEach(n => n.dismiss())
        liveNotifs = ({})
        clearPopups()
        notif.history = []
        notifView.setText("")
    }

    function invokeAction(notifId, actionId) {
        if (!(notifId in liveNotifs)) return
        const live = liveNotifs[notifId]
        const action = Object.values(live.actions).find(a => a.identifier === actionId)
        if (action) action.invoke()
        if (!live.resident) {
            live.dismiss()
            notif.dismissPopup(notifId)
        }
    }
}

