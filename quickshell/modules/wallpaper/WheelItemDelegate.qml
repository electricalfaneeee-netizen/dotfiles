import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Widgets
import QtQuick

Item {
    id: nodeContainer
    implicitHeight: Scaling.px(156)
    implicitWidth: Scaling.px(156)

    readonly property string wallPath: Wallpaper.allWallpapers[index] ?? ""
    readonly property bool isCurrent: wallPath.length > 0 && Wallpaper.currentWallpaper === wallPath
    readonly property bool assigningSlot: Wallpaper.selectedSlot !== -1
    readonly property bool highlighted: Wallpaper.wheelOpen && orbitMouse.containsMouse
    readonly property int countSafe: Math.max(1, wheelRepeater.count)

    // Subtle angular sweep as the wheel blooms open
    readonly property real baseAngle: (index / countSafe) * 2 * Math.PI - Math.PI / 2
    readonly property real angle: baseAngle - ((1.0 - wheelWindow.animProgress) * 0.14)

    x: wallpaperWheel.centerX + wallpaperWheel.orbitRadius * Math.cos(angle) - (width / 2)
    y: wallpaperWheel.centerY + wallpaperWheel.orbitRadius * Math.sin(angle) - (height / 2)
    z: (highlighted || isCurrent) ? 2 : 1

    property real hoverScale: !Wallpaper.wheelOpen
        ? 1.0
        : (orbitMouse.pressed ? 0.94 : (highlighted ? 1.08 : (isCurrent ? 1.04 : 1.0)))

    scale: (0.85 + 0.15 * wheelWindow.animProgress) * hoverScale
    opacity: wheelWindow.animProgress

    Behavior on hoverScale {
        NumberAnimation { duration: 150; easing.type: Easing.OutQuart }
    }

    // Matte backing ring separating the thumbnail from the orbital track
    Rectangle {
        anchors.centerIn: parent
        width: parent.width + Scaling.px(8)
        height: parent.height + Scaling.px(8)
        radius: height / 2
        color: Visual.surfaceContainerLow
        border.width: (nodeContainer.isCurrent || nodeContainer.highlighted || nodeContainer.assigningSlot) ? 1.5 : 1
        border.color: nodeContainer.highlighted
                      ? (nodeContainer.assigningSlot ? Visual.tertiary : Visual.primary)
                      : (nodeContainer.isCurrent
                         ? Visual.primary
                         : (nodeContainer.assigningSlot
                            ? Qt.alpha(Visual.tertiary, 0.45)
                            : Qt.alpha(Visual.outlineVariant, 0.50)))

        Behavior on border.color { ColorAnimation { duration: 150 } }
    }

    // Circular Wallpaper Thumbnail
    ClippingRectangle {
        anchors.fill: parent
        radius: height / 2
        color: Visual.surfaceContainerHigh

        Image {
            anchors.fill: parent
            source: nodeContainer.wallPath.length > 0 ? Qt.resolvedUrl(nodeContainer.wallPath) : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: Scaling.px(320)
            sourceSize.height: Scaling.px(320)
            asynchronous: true
            cache: true
        }
    }

    MouseArea {
        id: orbitMouse
        anchors.fill: parent
        enabled: Wallpaper.wheelOpen && nodeContainer.wallPath.length > 0
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Wallpaper.handleWheelClick(nodeContainer.wallPath)
    }
}

