pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool ready: sink?.ready ?? false

    readonly property real currentVolume: (ready && Number.isFinite(sink?.audio?.volume)) ? sink.audio.volume : 0
    readonly property bool muted: ready ? (sink?.audio?.muted ?? false) : false

    signal volumeChanged(real newValue)
    signal muteChanged(bool newState)

    onCurrentVolumeChanged: {
        if (ready && sink?.audio) {
            volumeChanged(currentVolume)
        }
    }

    onMutedChanged: {
	if (ready && sink?.audio) {
	    muteChanged(muted)
	}
    }

    PwObjectTracker {
        objects: [root.sink]
    }
}

