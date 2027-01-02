import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: profileCard
    Layout.fillWidth: true
    implicitHeight: Scaling.px(80)
    radius: Scaling.px(14)
    color: Qt.alpha(Visual.surfaceContainer, 0.5)

    property string user: Quickshell.env("USER") || "user"
    property string hostname: ""
    property string uptime: "0 0 0 0"

    property int upDays: 0
    property int upHours: 0
    property int upMinutes: 0
    property int upSeconds: 0

    function parseUptime(raw) {
        const t = Math.floor(Number(raw.trim().split(/\s+/)[0]))
        if (isNaN(t)) return
        upDays = Math.floor(t / 86400)
        upHours = Math.floor((t % 86400) / 3600)
        upMinutes = Math.floor((t % 3600) / 60)
        upSeconds = t % 60
        uptime = `${upDays} ${upHours} ${upMinutes} ${upSeconds}`
    }

    function pad2(n) {
        return n < 10 ? "0" + n : "" + n
    }

    FileView {
        path: "/etc/hostname"
        onLoaded: profileCard.hostname = this.text().trim()
    }

    FileView {
        id: uptimeFileView
        path: "/proc/uptime"
        onLoaded: profileCard.parseUptime(this.text())
        onFileChanged: profileCard.parseUptime(this.text())
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: uptimeFileView.reload()
    }

    ColumnLayout {
	anchors.centerIn: parent

        Text {
	    Layout.alignment: Qt.AlignHCenter
            text: `${profileCard.user}<font color="${Visual.tertiary}">@</font>${profileCard.hostname}`
            color: Visual.onSurface
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(16); weight: Font.Medium }
        }

	Rectangle {
	    Layout.fillWidth: true
	    implicitHeight: 1
	    color: Qt.alpha(Visual.tertiary, 0.5)
	}

        Row {
	    Layout.alignment: Qt.AlignHCenter
            spacing: Scaling.px(6)

            Text {
                text: "up"
                color: Visual.outline
                font { family: Visual.fontFamily; pixelSize: Scaling.sp(11) }
                anchors.verticalCenter: parent.verticalCenter
            }

            Row {
                visible: profileCard.upDays > 0
                spacing: 0
                RollingDigit { value: profileCard.pad2(profileCard.upDays)[0] }
                RollingDigit { value: profileCard.pad2(profileCard.upDays)[1] }
                Text {
                    text: "d"
                    color: Visual.tertiary
                    font { family: Visual.fontFamily; pixelSize: Scaling.sp(11); weight: Font.Medium }
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                spacing: 0
                RollingDigit { value: profileCard.pad2(profileCard.upHours)[0] }
                RollingDigit { value: profileCard.pad2(profileCard.upHours)[1] }
                Text {
                    text: "h"
                    color: Visual.tertiary
                    font { family: Visual.fontFamily; pixelSize: Scaling.sp(11); weight: Font.Medium }
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                spacing: 0
                RollingDigit { value: profileCard.pad2(profileCard.upMinutes)[0] }
                RollingDigit { value: profileCard.pad2(profileCard.upMinutes)[1] }
                Text {
                    text: "m"
                    color: Visual.tertiary
                    font { family: Visual.fontFamily; pixelSize: Scaling.sp(11); weight: Font.Medium }
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                spacing: 0
                RollingDigit { value: profileCard.pad2(profileCard.upSeconds)[0] }
                RollingDigit { value: profileCard.pad2(profileCard.upSeconds)[1] }
                Text {
                    text: "s"
                    color: Visual.tertiary
                    font { family: Visual.fontFamily; pixelSize: Scaling.sp(11); weight: Font.Medium }
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}

