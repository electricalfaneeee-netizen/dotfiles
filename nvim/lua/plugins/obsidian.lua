return {
    "epwalsh/obsidian.nvim",
    version = "*",
    lazy = true,
    ft = "markdown",

    dependencies = {
	"nvim-lua/plenary.nvim",
    },

    opts = {
	workspaces = {
	    {
		name = "school",
		path = "~/Obsidian Vault",
		overrides = {
		    notes_subdir = "notes",
		},
	    }
	},
    },

    log_level = vim.log.levels.INFO,
    
    daily_notes = {
	folder = "notes/dailies",
	date_format = "%m-%d-%Y",
	default_tags = { "daily-notes" },
	template = nil,
    },

    completion = {
	nvim_cmp = true,
	min_chars = 2,
    },

    mappings = {},

    new_notes_location = "notes_subdir",

    preferred_link_style = "wiki",

    disable_frontmatter = false,

    picker = {
	name = "telescope.nvim",
	note_mappings = {
	    new = "<C-n>",
	    insert_link = "<C-l>",
	},
	tag_mappings = {
	    tag_note = "<C-n>",
	    insert_tag = "<C-l>",
	},
    },

    search_max_lines = 500,

    attatchments = {
	img_folder = "imgs",
    },
}
