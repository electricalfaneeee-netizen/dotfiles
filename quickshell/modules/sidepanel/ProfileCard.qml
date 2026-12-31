import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    Layout.fillWidth: true
    implicitHeight: Scaling.px(114)
    radius: Scaling.px(14)
    color: Visual.surfaceContainer

    property string user: Quickshell.env("USER") || "user"
    property string hostname: ""

    FileView {
        path: "/etc/hostname"
        onLoaded: hostname = this.text().trim()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Scaling.px(16)
        spacing: Scaling.px(12)

	Text {
	    anchors.left: parent
	    text: `${user}<font color="${Visual.tertiary}">@</font>${hostname}`
	    color: Visual.onSurface
	    font { family: Visual.fontFamily; pixelSize: Scaling.sp(16) }
	}
    }
}

