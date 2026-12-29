vim.cmd.colorscheme("nvimcolors")
vim.api.nvim_create_autocmd("Signal", { pattern = "SIGUSR1", callback = function() vim.cmd.colorscheme("nvimcolors") end })
require("config.options")
require("config.keybinds")
require("config.lazy")
require'colorizer'.setup()
require("config.cmp")
require("config.neotree")
require("nvim-autopairs")
require("telescope").setup({
    defaults = {
	vimgrep_arguments = {
	    'rg',
	    '--color=never',
	    '--no-heading',
	    '--with-filename',
	    '--line-number',
	    '--column',
	    '--smart-case',
	    '--hidden',
	},
    },
})
