import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    Layout.fillWidth: true
    implicitHeight: Scaling.px(80)
    radius: Scaling.px(40)
    color: Visual.surfaceContainer
    border.width: 1
    border.color: Visual.tertiaryContainer

    Process { id: cmdRunner }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Scaling.px(15)
        spacing: Scaling.px(8)

        Repeater {
            model: [
                { icon: "\uf023", cmd: ["hyprlock"], danger: false },
                { icon: "\uf186", cmd: ["systemctl", "suspend"], danger: false },
                { icon: "\uf021", cmd: ["systemctl", "reboot"], danger: true },
                { icon: "\uf011", cmd: ["systemctl", "poweroff"], danger: true }
            ]

            delegate: Rectangle {
                id: btn
                property bool awaitingConfirm: false

                Timer {
                    id: confirmTimer
                    interval: 3000
                    onTriggered: btn.awaitingConfirm = false
                }

                Layout.alignment: Qt.AlignCenter
                width: Scaling.px(80)
                height: Scaling.px(50)
                radius: Scaling.px(30)

                color: {
                    if (btn.awaitingConfirm) return Visual.error
                    if (!mouseArea.containsMouse) return Visual.surfaceContainerLow
                    return modelData.danger ? Visual.primary : Visual.primaryContainer
                }

                border.width: 1
                border.color: mouseArea.containsMouse ? Visual.tertiary : Visual.outlineVariant

                Behavior on color { ColorAnimation { duration: 130 } }
                Behavior on border.color { ColorAnimation { duration: 130 } }

                Text {
                    anchors.centerIn: parent
                    text: btn.awaitingConfirm ? "✓" : modelData.icon
                    font.pixelSize: btn.awaitingConfirm ? Scaling.sp(20) : Scaling.sp(18)

                    color: {
                        if (btn.awaitingConfirm) return Visual.background
                        if (mouseArea.containsMouse && modelData.danger) return Visual.textOnPrimary
                        if (mouseArea.containsMouse) return Visual.textOnPrimaryContainer
                        return modelData.danger ? Visual.error : Visual.tertiary
                    }
                    Behavior on color { ColorAnimation { duration: 130 } }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onExited: {
                        btn.awaitingConfirm = false
                        confirmTimer.stop()
                    }
                    onClicked: {
                        if (modelData.danger && !btn.awaitingConfirm) {
                            btn.awaitingConfirm = true
                            confirmTimer.start()
                        } else {
                            btn.awaitingConfirm = false
                            confirmTimer.stop()
                            cmdRunner.exec(modelData.cmd)
                        }
                    }
                }
            }
        }
    }
}

