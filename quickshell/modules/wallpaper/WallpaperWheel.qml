import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

PanelWindow {
    id: wheelWindow
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    focusable: true

    visible: scrim.opacity > 0
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Trigger on wheelOpen rather than visible so closing fade-out releases focus immediately
    Connections {
        target: Wallpaper
        function onWheelOpenChanged() {
            if (Wallpaper.wheelOpen) {
                scrim.forceActiveFocus()
            }
        }
    }


    // Dimmed backdrop scrim with smooth fade
    Rectangle {
        id: scrim
        anchors.fill: parent
        color: Qt.alpha(Visual.background, 0.65)
        opacity: Wallpaper.wheelOpen ? 1.0 : 0.0

        Keys.onEscapePressed: {
            if (Wallpaper.selectedSlot !== -1) {
                Wallpaper.selectedSlot = -1 // Cancel slot assignment first
            } else {
                Wallpaper.toggleWheel()
            }
        }

        Behavior on opacity {
            NumberAnimation { duration: 200; easing.type: Easing.OutQuart }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                Wallpaper.selectedSlot = -1
                Wallpaper.toggleWheel()
            }
        }

        // Main Orbital Ring Base
        Rectangle {
            id: wallpaperWheel
            implicitHeight: Scaling.px(760)
            implicitWidth: Scaling.px(760)
            radius: height / 2
            color: Qt.alpha(Visual.surfaceContainerLow, 0.90)
            border.width: 1
            border.color: Qt.alpha(Visual.outlineVariant, 0.55)
            anchors.centerIn: parent

            scale: Wallpaper.wheelOpen ? 1.0 : 0.94
            Behavior on scale {
                NumberAnimation { duration: 240; easing.type: Easing.OutQuart }
            }

            property real centerX: width / 2
            property real centerY: height / 2
            property real orbitRadius: width / 2

            // Block clicks inside the wheel from closing the scrim
            MouseArea {
                anchors.fill: parent
            }

            // Subtle orbital guide track connecting the circular thumbnails
            Rectangle {
                anchors.centerIn: parent
                width: wallpaperWheel.orbitRadius * 2
                height: width
                radius: width / 2
                color: "transparent"
                border.width: 1
                border.color: Qt.alpha(Visual.outlineVariant, 0.30)
            }

            Repeater {
                id: wheelRepeater
                model: Wallpaper.allWallpapers.length

                delegate: Item {
                    id: nodeContainer
                    implicitHeight: Scaling.px(164)
                    implicitWidth: Scaling.px(164)

                    property string wallPath: Wallpaper.allWallpapers[index]
                    property bool isCurrent: Wallpaper.currentWallpaper === wallPath
                    property real angle: (index / wheelRepeater.count) * 2 * Math.PI - Math.PI / 2

                    x: wallpaperWheel.centerX + wallpaperWheel.orbitRadius * Math.cos(angle) - (width / 2)
                    y: wallpaperWheel.centerY + wallpaperWheel.orbitRadius * Math.sin(angle) - (height / 2)

                    scale: orbitMouse.pressed ? 0.95 : (orbitMouse.containsMouse || isCurrent ? 1.06 : 1.0)
                    Behavior on scale {
                        NumberAnimation { duration: 160; easing.type: Easing.OutQuart }
                    }

                    // Circular Wallpaper Thumbnail
                    ClippingRectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: Visual.surfaceContainerHigh

                        Image {
                            anchors.fill: parent
                            source: Qt.resolvedUrl(nodeContainer.wallPath)
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: Scaling.px(320)
                            sourceSize.height: Scaling.px(320)
                        }
                    }

                    // Crisp 1.5px Rim Overlay
                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: "transparent"
                        border.width: (nodeContainer.isCurrent || Wallpaper.selectedSlot !== -1) ? 2 : 1
                        border.color: (nodeContainer.isCurrent || orbitMouse.containsMouse)
                                      ? Visual.tertiary
                                      : (Wallpaper.selectedSlot !== -1 
                                         ? Qt.alpha(Visual.tertiary, 0.45) 
                                         : Qt.alpha(Visual.outlineVariant, 0.65))

                        Behavior on border.color { ColorAnimation { duration: 150 } }
                    }

                    MouseArea {
                        id: orbitMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Wallpaper.handleWheelClick(nodeContainer.wallPath)
                    }
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                anchors.margins: Scaling.px(50)
                spacing: Scaling.px(50)

                Repeater {
                    id: circadianRepeater
                    model: 3
                    delegate: Item {
                        id: circadianNode
                        implicitHeight: Scaling.px(100)
                        implicitWidth: Scaling.px(300)

                        property string rotWallPath: Wallpaper.rotationSlots[index] ?? ""
                        property bool isSelected: Wallpaper.selectedSlot === index
                        property bool isActive: Wallpaper.activeSlot === index

                        scale: circadianMouse.pressed ? 0.95 : (circadianMouse.containsMouse || isSelected ? 1.06 : 1.0)
                        Behavior on scale {
                            NumberAnimation { duration: 160; easing.type: Easing.OutQuart }
                        }

                        ClippingRectangle {
                            id: pillClip
                            anchors.fill: parent
                            radius: parent.height / 2
                            color: Visual.surfaceContainerHigh

                            layer.enabled: true
                            layer.effect: MultiEffect {
                                saturation: !Wallpaper.autoRotate ? -1.0 : 0.0
                                Behavior on saturation { NumberAnimation { duration: 200; easing.type: Easing.OutQuart } }
                            }

                            Image {
                                anchors.fill: parent
                                source: Qt.resolvedUrl(circadianNode.rotWallPath)
                                fillMode: Image.PreserveAspectCrop
                                sourceSize.width: Scaling.px(400)
                                sourceSize.height: Scaling.px(200)
                            }

                            Text {
                                anchors.centerIn: parent
                                text: index === 0 ? "DAWN" : (index === 1 ? "NOON" : "DUSK")

                                color: circadianNode.isSelected
                                       ? Visual.tertiary
                                       : Visual.onSurface

                                font {
                                    family: Visual.fontFamily
                                    pixelSize: Scaling.sp(13)
                                    bold: true
                                    letterSpacing: 2.2
                                }

                                style: Text.Outline
                                styleColor: Qt.alpha(Visual.background, 0.85)

                                Behavior on color { ColorAnimation { duration: 150 } }
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: parent.height / 2
                            color: "transparent"
                            border.width: (circadianNode.isSelected || circadianNode.isActive) ? 2 : 1
                            border.color: (circadianNode.isSelected || circadianNode.isActive || circadianMouse.containsMouse)
                                          ? Visual.tertiary
                                          : Qt.alpha(Visual.outlineVariant, 0.65)

                            Behavior on border.color { ColorAnimation { duration: 150 } }
                        }

                        MouseArea {
                            id: circadianMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    Wallpaper.toggleAutoRotate() // Or Wallpaper.autoRotate = !Wallpaper.autoRotate
                                } else {
                                    Wallpaper.selectSlot(index)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

