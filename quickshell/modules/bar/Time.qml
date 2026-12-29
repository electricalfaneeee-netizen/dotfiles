import "../../theme"
import "../../services/"

import Quickshell
import QtQuick

Item {
    anchors.centerIn: parent
    implicitWidth: clockRow.implicitWidth
    implicitHeight: clockRow.implicitHeight

    SystemClock { id: clock; precision: SystemClock.Minutes }

    property int hour12: (clock.hours % 12) === 0 ? 12 : (clock.hours % 12)
    property string minuteStr: clock.minutes < 10 ? "0" + clock.minutes : "" + clock.minutes
    property string ampm: clock.hours >= 12 ? "PM" : "AM"

    Row {
        id: clockRow
        anchors.centerIn: parent
        anchors.verticalCenterOffset: Scaling.px(2)
        spacing: Scaling.px(2)

        Text {
            text: hour12
            color: Visual.onSurface
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(32); bold: true }
            anchors.baseline: colonText.baseline
        }
        Text {
            id: colonText
            text: ":"
            color: Visual.tertiary
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(30); bold: true }
        }
        Text {
            text: minuteStr
            color: Visual.onSurface
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(32); weight: Font.Light }
            anchors.baseline: colonText.baseline
        }
        Text {
            text: " " + ampm
            color: Visual.tertiary
            font { family: Visual.fontFamily; pixelSize: Scaling.sp(15); bold: true; letterSpacing: 1.5 }
            anchors.baseline: colonText.baseline
        }
    }
}

