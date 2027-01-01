pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: notif

    readonly property string notifFile: "/tmp/notifs.json"

    NotificationServer {
	id: notifServer
	actionsSupported: true
	bodyMarkupSupported: true
	imageSupported: true
	persistenceSupported: true
	onNotification: (n) => {
	    n.tracked = true

            const entry = JSON.stringify({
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
            })

            notifView.setText(notifView.text() + entry + "\n")
	}
    }

    FileView {
	id: notifView
	path: notif.notifFile
	blockLoading: true
    }

    function clearNotifs() {
	notifView.setText("")
    }
}

