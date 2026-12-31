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
    readonly property bool isKeyboardFocused: Wallpaper.wheelOpen && wallpaperWheel.focusedIndex === index
    readonly property bool assigningSlot: Wallpaper.selectedSlot !== -1
    readonly property bool highlighted: Wallpaper.wheelOpen && (orbitMouse.containsMouse || isKeyboardFocused)

    readonly property int totalCount: Math.max(1, wheelRepeater.count)
    readonly property int slots: Math.min(totalCount, wallpaperWheel.maxVisibleSlots)
    readonly property bool isOverflowing: totalCount > wallpaperWheel.maxVisibleSlots

    // Continuous circular position around the ring; items smoothly taper out near the bottom gap
    readonly property real circularPos: (((index - wallpaperWheel.scrollIndex) % totalCount) + totalCount) % totalCount
    // Split the hidden wrap-around zone evenly between the right tail and left head
    readonly property real hiddenSpan: totalCount - slots
    readonly property real normalizedSlot: isOverflowing
	? (circularPos <= (slots + hiddenSpan * 0.5) ? circularPos : (circularPos - totalCount))
	: index

    // Leave a clean ~58° breathing gap at the bottom (Math.PI / 2) when overflowing
    readonly property real gapAngle: isOverflowing ? (Math.PI * 0.32) : 0.0
    readonly property real usableSpan: (2 * Math.PI) - gapAngle
    readonly property real startAngle: (Math.PI / 2) + (gapAngle / 2)

    readonly property real slotFraction: slots > 1 ? (normalizedSlot / slots) : 0.0
    readonly property real baseAngle: startAngle + (slotFraction * usableSpan)
    readonly property real angle: baseAngle - ((1.0 - wheelWindow.animProgress) * 1.1)

    // Smoothly fade/shrink items that scroll past the visible arc instead of hard-stacking thumbnails
    readonly property real outOfArcAmount: !isOverflowing
        ? 0.0
        : (normalizedSlot < 0 ? Math.min(1.0, -normalizedSlot) : Math.max(0.0, normalizedSlot - slots))

    readonly property real arcVisibility: Math.max(0.0, 1.0 - (outOfArcAmount * 1.6))

    x: wallpaperWheel.centerX + wallpaperWheel.orbitRadius * Math.cos(angle) - (width / 2)
    y: wallpaperWheel.centerY + wallpaperWheel.orbitRadius * Math.sin(angle) - (height / 2)
    z: highlighted ? 30 : (isCurrent ? 20 : 12)

    property real hoverScale: !Wallpaper.wheelOpen
        ? 1.0
        : (orbitMouse.pressed ? 0.94 : (highlighted ? 1.08 : (isCurrent ? 1.04 : 1.0)))

    scale: (0.86 + 0.14 * wheelWindow.animProgress) * (0.75 + 0.25 * arcVisibility) * hoverScale
    opacity: wheelWindow.animProgress * arcVisibility
    visible: opacity > 0.02

    Behavior on hoverScale {
        NumberAnimation { duration: 150; easing.type: Easing.OutQuart }
    }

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
        enabled: Wallpaper.wheelOpen && nodeContainer.wallPath.length > 0 && nodeContainer.arcVisibility > 0.5
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            wallpaperWheel.focusedIndex = index
            Wallpaper.handleWheelClick(nodeContainer.wallPath)
        }
    }
}

