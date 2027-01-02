pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: notif

    readonly property string notifFile: "/tmp/notifs.json"
    property alias history: historyModel
    property alias popups: popupModel
    property var liveNotifs: ({})
    property bool dnd: false

    ListModel { id: historyModel }
    ListModel { id: popupModel }

    function loadHistoryFromRaw(raw) {
        historyModel.clear()
        if (!raw) return
        const lines = raw.split(/\r?\n/).filter(l => l.trim() !== "")
        for (const line of lines) {
            try {
                const item = JSON.parse(line)
                historyModel.append({
                    notifId: item.id ?? item.notifId ?? -1,
                    image: item.image ?? "",
                    appIcon: item.appIcon ?? "",
                    appName: item.appName ?? "",
                    summary: item.summary ?? "",
                    body: item.body ?? "",
                    urgency: item.urgency ?? 1,
                    expireTimeout: item.expireTimeout ?? 0,
                    actionsJson: JSON.stringify(item.actions ?? [])
                })
            } catch (e) {}
        }
    }

    function saveHistory() {
        const lines = []
        for (let i = 0; i < historyModel.count; i++) {
            const m = historyModel.get(i)
            lines.push(JSON.stringify({
                id: m.notifId,
                image: m.image,
                appIcon: m.appIcon,
                appName: m.appName,
                summary: m.summary,
                body: m.body,
                urgency: m.urgency,
                expireTimeout: m.expireTimeout,
                actions: m.actionsJson ? JSON.parse(m.actionsJson) : []
            }))
        }
        notifView.setText(lines.join("\n"))
    }

    Component.onCompleted: {
        loadHistoryFromRaw(notifView.text().trim())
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
                notifId: n.id,
                image: n.image,
                appIcon: n.appIcon,
                appName: n.appName,
                summary: n.summary,
                body: n.body,
                urgency: n.urgency,
                expireTimeout: n.expireTimeout,
                actionsJson: JSON.stringify(actionsSerialized)
            }

            historyModel.insert(0, entry)
            saveHistory()

            if (!notif.dnd || n.urgency === 2) {
                popupModel.insert(0, entry)
            }
        }
    }

    FileView {
        id: notifView
        path: notif.notifFile
        blockLoading: true

        onLoaded: {
            loadHistoryFromRaw(text().trim())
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

    function removeFromHistory(notifId) {
        for (let i = historyModel.count - 1; i >= 0; i--) {
            if (historyModel.get(i).notifId === notifId) {
                historyModel.remove(i)
            }
        }
        saveHistory()
    }

    function clearPopups() {
        popupModel.clear()
    }

    function clearNotifs() {
        Object.values(liveNotifs).forEach(n => n.dismiss())
        liveNotifs = ({})
        clearPopups()
        historyModel.clear()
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

