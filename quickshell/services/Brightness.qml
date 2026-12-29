pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string deviceDir: ""
    property int maxBrightness: 100
    property real _brightness: 1.0
    readonly property real currentBrightness: _brightness

    property bool paused: false
    property bool initialized: false

    signal brightnessChanged(real newValue)

    Process {
        id: detectProc
        running: true
        command: ["sh", "-c", "ls -d /sys/class/backlight/* 2>/dev/null | head -n 1"]

        stdout: StdioCollector {
            onStreamFinished: {
                const path = this.text.trim()
                if (path !== "") {
                    root.deviceDir = path
                }
            }
        }
    }

    FileView {
        id: maxFile
        path: root.deviceDir !== "" ? root.deviceDir + "/max_brightness" : ""
        onLoaded: {
            const val = parseInt(text().trim(), 10)
            if (!isNaN(val) && val > 0) {
                root.maxBrightness = val
                brightnessFile.reload()
            }
        }
    }

    FileView {
        id: brightnessFile
        path: root.deviceDir !== "" ? root.deviceDir + "/brightness" : ""
        watchChanges: true

        onFileChanged: reload()

        onLoaded: {
            if (!root.paused && root.maxBrightness > 0) {
                const raw = parseInt(text().trim(), 10)
                if (!isNaN(raw)) {
                    root._brightness = Math.max(0, Math.min(1, raw / root.maxBrightness))
                    root.initialized = true
                }
            }
        }
    }

    onCurrentBrightnessChanged: {
        if (initialized) {
            brightnessChanged(currentBrightness)
        }
    }
}

