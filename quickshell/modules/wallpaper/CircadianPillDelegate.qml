import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects

Item {
    id: circadianNode
    implicitHeight: Scaling.px(88)
    implicitWidth: Scaling.px(292)

    readonly property string rotWallPath: Wallpaper.rotationSlots[index] ?? ""
    readonly property bool isSelected: Wallpaper.selectedSlot === index
    readonly property bool isActive: Wallpaper.activeSlot === index
    readonly property bool highlighted: Wallpaper.wheelOpen && circadianMouse.containsMouse
    readonly property string slotLabel: index === 0 ? "DAWN" : (index === 1 ? "NOON" : "DUSK")

    property real pillHoverScale: !Wallpaper.wheelOpen
        ? 1.0
        : (circadianMouse.pressed ? 0.96 : ((highlighted || isSelected) ? 1.04 : 1.0))

    scale: (0.94 + 0.06 * wheelWindow.animProgress) * pillHoverScale

    Behavior on pillHoverScale {
        NumberAnimation { duration: 150; easing.type: Easing.OutQuart }
    }

    ClippingRectangle {
        id: pillClip
        anchors.fill: parent
        radius: height / 2
        color: Visual.surfaceContainerHigh

        layer.enabled: !Wallpaper.autoRotate || pillSaturation.saturation < -0.01
        layer.effect: MultiEffect {
            id: pillSaturation
            saturation: !Wallpaper.autoRotate ? -1.0 : 0.0
            Behavior on saturation { NumberAnimation { duration: 200; easing.type: Easing.OutQuart } }
        }

        Image {
            anchors.fill: parent
            source: circadianNode.rotWallPath.length > 0 ? Qt.resolvedUrl(circadianNode.rotWallPath) : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: Scaling.px(420)
            sourceSize.height: Scaling.px(180)
            asynchronous: true
            cache: true
        }

        // Soft tonal scrim for crisp label legibility over any wallpaper
        Rectangle {
            anchors.fill: parent
            color: circadianNode.isSelected
                   ? Qt.alpha(Visual.tertiaryContainer, 0.55)
                   : Qt.alpha(Visual.background, circadianNode.isActive ? 0.35 : 0.48)

            Behavior on color { ColorAnimation { duration: 160 } }
        }

        Text {
            anchors.centerIn: parent
            text: circadianNode.slotLabel

            color: circadianNode.isSelected
                   ? Visual.textOnTertiaryContainer
                   : (circadianNode.isActive ? Visual.primary : Visual.onSurface)

            font {
                family: Visual.fontFamily
                pixelSize: Scaling.sp(13)
                weight: Font.DemiBold
                letterSpacing: 3.0
            }

            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
        border.width: (circadianNode.isSelected || circadianNode.isActive) ? 2 : 1
        border.color: circadianNode.isSelected
                      ? Visual.tertiary
                      : (circadianNode.isActive
                         ? Visual.primary
                         : (circadianNode.highlighted
                            ? Qt.alpha(Visual.onSurfaceVariant, 0.85)
                            : Qt.alpha(Visual.outlineVariant, 0.55)))

        Behavior on border.color { ColorAnimation { duration: 150 } }
    }

    MouseArea {
        id: circadianMouse
        anchors.fill: parent
        enabled: Wallpaper.wheelOpen
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                Wallpaper.toggleAutoRotate()
            } else {
                Wallpaper.selectSlot(index)
            }
        }
    }
}

