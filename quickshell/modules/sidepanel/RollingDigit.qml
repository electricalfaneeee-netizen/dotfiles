import "../../theme"

import QtQuick

Item {
    id: digitRoot
    property string value: "0"
    property string currentText: value
    property string incomingText: value
    property real progress: 1.0

    implicitWidth: measure.implicitWidth
    implicitHeight: measure.implicitHeight
    clip: true

    onValueChanged: {
        if (value === currentText) return
        incomingText = value
        rollAnim.restart()
    }

    SequentialAnimation {
        id: rollAnim
        PropertyAction { target: digitRoot; property: "progress"; value: 0.0 }
        NumberAnimation {
            target: digitRoot
            property: "progress"
            to: 1.0
            duration: 240
            easing.type: Easing.OutQuart
        }
        ScriptAction {
            script: digitRoot.currentText = digitRoot.incomingText
        }
    }

    Text {
        id: measure
        text: "8"
        visible: false
        font { family: Visual.fontFamily; pixelSize: Scaling.sp(12); weight: Font.Medium }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: digitRoot.progress * digitRoot.height
        opacity: 1.0 - digitRoot.progress
        text: digitRoot.currentText
        color: Visual.onSurfaceVariant
        font: measure.font
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (digitRoot.progress - 1.0) * digitRoot.height
        opacity: digitRoot.progress
        text: digitRoot.incomingText
        color: Visual.onSurfaceVariant
        font: measure.font
    }
}

