import "../../theme"
import "../../services/"

import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: bar
    anchors.left: true
    anchors.right: true
    anchors.top: true

    implicitHeight: Scaling.px(64)
    color: "transparent"

    readonly property real cornerRadius: Scaling.px(22)
    readonly property real sidePanelWidth: Scaling.px(440)

    property real rightRadius: PanelState.isOpen ? 0 : cornerRadius
    property real junctionCut: PanelState.isOpen ? (sidePanelWidth + cornerRadius) : 0

    Behavior on rightRadius {
        NumberAnimation {
            duration: PanelState.isOpen ? 320 : 280
            easing.type: Easing.BezierSpline
            easing.bezierCurve: PanelState.isOpen
                ? [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
                : [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]
        }
    }

    Behavior on junctionCut {
        NumberAnimation {
            duration: PanelState.isOpen ? 320 : 280
            easing.type: Easing.BezierSpline
            easing.bezierCurve: PanelState.isOpen
                ? [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
                : [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]
        }
    }

    Canvas {
        id: barCanvas
        anchors.fill: parent

        property color fillColor: Qt.alpha(Visual.surfaceContainerLow, 0.90)
        property color strokeColor: Qt.alpha(Visual.outlineVariant, 0.55)
        property real rL: bar.cornerRadius
        property real rR: bar.rightRadius
        property real cut: bar.junctionCut

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onRLChanged: requestPaint()
        onRRChanged: requestPaint()
        onCutChanged: requestPaint()
        onFillColorChanged: requestPaint()
        onStrokeColorChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();

            var w = width;
            var h = height;
            var rLeft = Math.min(rL, h, w * 0.5);
            var rRight = Math.max(0, Math.min(rR, h, w * 0.5));

            // 1. Fill shape (closed path for background)
            ctx.beginPath();
            ctx.moveTo(0, 0);
            ctx.lineTo(w, 0);
            ctx.lineTo(w, h - rRight);
            if (rRight > 0.5) {
                ctx.arcTo(w, h, w - rRight, h, rRight);
            } else {
                ctx.lineTo(w, h);
            }
            ctx.lineTo(rLeft, h);
            ctx.arcTo(0, h, 0, h - rLeft, rLeft);
            ctx.closePath();
            ctx.fillStyle = fillColor;
            ctx.fill();

            // 2. Stroke outer border ONLY (never closes across top or junction)
            ctx.lineWidth = 1;
            ctx.strokeStyle = strokeColor;

            // Left edge -> bottom-left curve -> bottom edge up to the junction cut
            var stopX = Math.max(rLeft, w - Math.max(rRight, cut));
            ctx.beginPath();
            ctx.moveTo(0.5, 0);
            ctx.lineTo(0.5, h - rLeft);
            ctx.arcTo(0.5, h - 0.5, rLeft, h - 0.5, rLeft);
            ctx.lineTo(stopX, h - 0.5);
            ctx.stroke();

            // Bottom-right curve -> right edge (visible when closed, retracts as panel opens)
            if (rRight > 0.5) {
                ctx.beginPath();
                ctx.moveTo(w - rRight, h - 0.5);
                ctx.arcTo(w - 0.5, h - 0.5, w - 0.5, h - rRight, rRight);
                ctx.lineTo(w - 0.5, 0);
                ctx.stroke();
            }
        }
    }

    // Perfectly centered two-tone clock
    Time {}

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Scaling.px(18)
        anchors.rightMargin: Scaling.px(16)
        spacing: Scaling.px(10)

        Workspaces {}

        Rectangle {
            visible: windowInfo.activeWindow !== ""
            Layout.preferredWidth: 1
            Layout.preferredHeight: Scaling.px(20)
            Layout.leftMargin: Scaling.px(4)
            Layout.rightMargin: Scaling.px(2)
            color: Qt.alpha(Visual.outlineVariant, 0.6)
        }

        WindowInfo { id: windowInfo }

        Item { Layout.fillWidth: true }

        WallpaperButton {}
        SysInfo {}
        MenuButton {}
    }
}

