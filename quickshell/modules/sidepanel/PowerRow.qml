import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
    Layout.fillWidth: true
    implicitHeight: Scaling.px(74)
    radius: Scaling.px(14)
    color: Visual.surfaceContainer
    border.width: 1
    border.color: Qt.alpha(Visual.outlineVariant, 0.5)

    Process { id: cmdRunner }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Scaling.px(12)
        spacing: Scaling.px(10)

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

                border.width: 1
                border.color: {
                    if (btn.awaitingConfirm) return Visual.error
                    if (mouseArea.containsMouse) return Qt.alpha(Visual.tertiary, 0.75)
                    return Qt.alpha(Visual.outlineVariant, 0.45)
                }

                Timer {
                    id: confirmTimer
                    interval: 3000
                    onTriggered: btn.awaitingConfirm = false
                }

                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Scaling.px(10)
                scale: mouseArea.pressed ? 0.94 : 1.0

                color: {
                    if (btn.awaitingConfirm) return Visual.error
                    if (!mouseArea.containsMouse) return Visual.surfaceContainerLow
                    return modelData.danger ? Visual.primary : Visual.primaryContainer
                }

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                Text {
                    anchors.centerIn: parent
                    text: btn.awaitingConfirm ? "✓" : modelData.icon
                    font { family: "Symbols Nerd Font"; pixelSize: btn.awaitingConfirm ? Scaling.sp(18) : Scaling.sp(16) }

                    color: {
                        if (btn.awaitingConfirm) return Visual.background
                        if (mouseArea.containsMouse && modelData.danger) return Visual.textOnPrimary
                        if (mouseArea.containsMouse) return Visual.textOnPrimaryContainer
                        return modelData.danger ? Visual.error : Visual.tertiary
                    }
                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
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

