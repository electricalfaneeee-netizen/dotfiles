import "theme"
import "services"
import "modules/bar"
import "modules/sidepanel"
import "modules/osd"

import Quickshell

ShellRoot {
    Variants {
	model: Quickshell.screens

	Scope {
	    required property ShellScreen modelData

	    Bar {
		screen: modelData
	    }

	    SidePanel {
		screen: modelData
	    }

	    Osd {
		screen: modelData
	    }
	}
    }
}
