pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: notif

    readonly property string notifFile: "/tmp/notifs.json"
    property var history: []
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
	notif.history = []
	notifView.setText("")
    }
}

