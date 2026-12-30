pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: wp

    readonly property string wallDir: Quickshell.shellPath("../wallpapers")
    readonly property string rotDir: wallDir + "/rotation"

    // Customizable 10h -> 4h -> 10h schedule (default starts at 06:00)
    property int cycleStartHour: 0
    property int slot1Hours: 10 // 00:00 - 10:00
    property int slot2Hours: 4  // 10:00 - 14:00 (remaining 10h is slot 3: 14:00 - 24:00)

    property bool autoRotate: true
    property string currentWallpaper: ""
    property var allWallpapers: []
    property var rotationSlots: [] // [slot0Path, slot1Path, slot2Path]
    property int activeSlot: -1

    property bool wheelOpen: false

    Process { id: applyProc }

    // Scan ~/Wallpapers and ~/Wallpapers/rotation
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
                wp.evaluateSchedule()
            }
        }
    }

    function apply(path, manual = true) {
        if (!path || path === currentWallpaper) return
        if (manual) autoRotate = false
        currentWallpaper = path

        const cmd = `awww img "${path}" --transition-type swipe --transition-angle 30 --transition-duration 1.2 --transition-fps 60 && matugen image "${path}" -t scheme-smart --source-color-index 0`
        applyProc.exec(["sh", "-c", cmd])
    }

    function replaceSlot(path, slot) {
        if (!path || slot < 0 || slot > 2) return

        const oldPath = rotationSlots[slot] || ""
        const prefix = `0${slot + 1}_` // Produces 01_, 02_, or 03_

        // Strip any existing 0#_ prefix from the incoming file just in case
        const rawNewName = path.split("/").pop().replace(/^0\d_/, "")
        const destPath = `${rotDir}/${prefix}${rawNewName}`

        if (oldPath === destPath || path === destPath) return

        // Shell script safely handles filenames with spaces via positional arguments ($1, $2, $3, $4)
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
        if (!autoRotate || rotationSlots.length === 0) return
        const now = new Date()
        const slot = Math.min(computeSlot(now.getHours()), rotationSlots.length - 1)
        activeSlot = slot
        apply(rotationSlots[slot], false)
    }

    function toggleWheel() {
	wheelOpen = !wheelOpen
    }

    SystemClock {
        precision: SystemClock.Minutes
        onMinutesChanged: wp.evaluateSchedule()
    }
}

