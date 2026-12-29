pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property real factor: {
        const envScale = parseFloat(Quickshell.env("QS_SCALE"))
        if (!isNaN(envScale) && envScale > 0) return envScale
        const h = Quickshell.screens[0]?.height ?? 1080
        return Math.max(1.0, h / 1080.0)
    }

    function px(val) { return Math.round(val * factor) }
    function sp(val) { return Math.round(val * factor) }
}

