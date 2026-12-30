pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: wp

    readonly property string wallDir: Quickshell.shellPath("../wallpapers")
    readonly property string rotDir: wallDir + "/rotation"
    readonly property string stateFile: "/tmp/qs_wallpaper_state.json"

    // Customizable 10h -> 6h -> 8h schedule
    property int cycleStartHour: 0
    property int slot1Hours: 10 // 00:00 - 10:00
    property int slot2Hours: 6  // 10:00 - 16:00 (remaining 8h is slot 3: 16:00 - 24:00)

    property bool autoRotate: true
    property string currentWallpaper: ""
    property var allWallpapers: []
    property var rotationSlots: [] // [slot0Path, slot1Path, slot2Path]
    property int activeSlot: -1

    property int selectedSlot: -1
    property bool wheelOpen: false
    property bool stateLoaded: false

    // Persist state across matugen QML hot-reloads
    FileView {
        id: stateView
        path: wp.stateFile
        onLoaded: {
            try {
                const parsed = JSON.parse(text())
                if (typeof parsed.autoRotate === "boolean") wp.autoRotate = parsed.autoRotate
                if (typeof parsed.currentWallpaper === "string") wp.currentWallpaper = parsed.currentWallpaper
            } catch (e) {}
            wp.stateLoaded = true
            if (wp.rotationSlots.length > 0) wp.evaluateSchedule()
        }
        onLoadFailed: {
            wp.stateLoaded = true
            if (wp.rotationSlots.length > 0) wp.evaluateSchedule()
        }
    }

    function saveState() {
        stateView.setText(JSON.stringify({
            autoRotate: wp.autoRotate,
            currentWallpaper: wp.currentWallpaper
        }))
    }

    Process {
        id: applyProc
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim().length > 0) console.warn("[Wallpaper.apply error]:", text.trim())
            }
        }
    }

    Process {
        id: replaceProc
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim().length > 0) console.warn("[Wallpaper.replaceSlot error]:", text.trim())
            }
        }
        onExited: {
            scanProc.running = true
            rotScanProc.running = true
        }
    }

    Process {
        id: scanProc
        command: ["sh", "-c", `find "${wp.wallDir}" -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | sort`]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                wp.allWallpapers = text.trim().split("\n").filter(s => s.length > 0)
            }
        }
    }

    Process {
        id: rotScanProc
        command: ["sh", "-c", `find "${wp.rotDir}" -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | sort | head -n 3`]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                wp.rotationSlots = text.trim().split("\n").filter(s => s.length > 0)
                if (wp.stateLoaded) wp.evaluateSchedule()
            }
        }
    }

    Timer {
	id: closeWheelTimer
	interval: 250
	onTriggered: wheelOpen = false
    }

    function apply(path, manual = true) {
        if (!path) return
	if (manual && path === currentWallpaper && !autoRotate) {
	    resumeSchedule()
	    return
	}

        if (path === currentWallpaper) return

        if (manual) autoRotate = false
        currentWallpaper = path
        saveState()

        const cmd = `awww img "$1" --transition-type wipe --transition-angle 25 --transition-duration 1.2 --transition-fps 60; matugen image "$1" -t scheme-fidelity --source-color-index 0`
        applyProc.exec(["sh", "-c", cmd, "sh", path])

	closeWheelTimer.restart()
    }

    function handleWheelClick(path) {
        if (selectedSlot >= 0 && selectedSlot <= 2) {
            const targetSlot = selectedSlot
            selectedSlot = -1
            replaceSlot(path, targetSlot)
        } else {
            apply(path, true)
        }
    }

    function selectSlot(slot) {
        selectedSlot = (selectedSlot === slot) ? -1 : slot
    }

    function resumeSchedule() {
        autoRotate = true
        selectedSlot = -1
        saveState()
        evaluateSchedule()
    }

    function replaceSlot(path, slot) {
        if (!path || slot < 0 || slot > 2) return

        const oldPath = rotationSlots[slot] || ""
        const prefix = `0${slot + 1}_`
        const rawNewName = path.split("/").pop().replace(/^0\d_/, "")
        const destPath = `${rotDir}/${prefix}${rawNewName}`

        if (oldPath === destPath || path === destPath) return

        const script = `
            mkdir -p "$4"
            if [ -n "$1" ] && [ -f "$1" ]; then
                old_base=$(basename "$1")
                clean_old=$(echo "$old_base" | sed -E 's/^0[0-9]+_//')
                mv "$1" "$3/$clean_old"
            fi
            if [ -f "$2" ]; then
                mv "$2" "$5"
            fi
        `
        replaceProc.exec(["sh", "-c", script, "sh", oldPath, path, wallDir, rotDir, destPath])
    }

    function computeSlot(hour) {
        const offset = (hour - cycleStartHour + 24) % 24
        if (offset < slot1Hours) return 0
        if (offset < slot1Hours + slot2Hours) return 1
        return 2
    }

    function evaluateSchedule() {
        if (!stateLoaded || !autoRotate || rotationSlots.length === 0) return
        const now = new Date()
        const slot = Math.min(computeSlot(now.getHours()), rotationSlots.length - 1)
        activeSlot = slot
        apply(rotationSlots[slot], false)
    }

    function toggleWheel() {
        wheelOpen = !wheelOpen
        if (!wheelOpen) selectedSlot = -1
    }

    SystemClock {
        precision: SystemClock.Minutes
        onMinutesChanged: wp.evaluateSchedule()
    }
}

