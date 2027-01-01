pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: notif

    readonly property string notifFile: "/tmp/notifs.json"
    property var history: []
    property var liveNotifs: ({})
    property bool dnd: false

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
	    n.closed.connect(() => { delete liveNotifs[n.id] })

            const entry = {
                id: n.id,
                image: n.image,
                appIcon: n.appIcon,
                appName: n.appName,
                summary: n.summary,
                body: n.body,
                urgency: n.urgency,
                actions: n.actions.map(a => ({
                    identifier: a.identifier,
                    text: a.text
                }))
            }

	    notif.history = [entry, ...notif.history]
	    notifView.setText(notif.history.map(item => JSON.stringify(item)).join("\n"))
	}
    }

    FileView {
	id: notifView
	path: notif.notifFile
	blockLoading: true
    }

    function clearNotifs() {
	Object.values(liveNotifs).forEach(n => n.dismiss())
	liveNotifs = ({})
	notif.history = []
	notifView.setText("")
    }

    function invokeAction(notifId, actionId) {
	if (!(notifId in liveNotifs)) return
	const live = liveNotifs[notifId]
	const action = Object.values(live.actions).find(a => a.identifier === actionId)
	action.invoke()
	live.resident ? "" : live.dismiss()
    }
}

