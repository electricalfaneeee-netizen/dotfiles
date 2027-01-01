import "theme"
import "services"
import "modules/bar"
import "modules/notifications"
import "modules/sidepanel"
import "modules/osd"
import "modules/wallpaper"

import Quickshell

ShellRoot {
    Variants {
	model: Quickshell.screens

	Scope {
	    required property ShellScreen modelData

	    Bar {
		screen: modelData
	    }

	    NotifPopups {
		screen: modelData
	    }

	    SidePanel {
		screen: modelData
	    }

	    Osd {
		screen: modelData
	    }

	    WallpaperWheel {
		screen: modelData
	    }
	}
    }
}
