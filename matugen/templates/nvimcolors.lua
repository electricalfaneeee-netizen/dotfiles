vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") then
    vim.cmd("syntax reset")
end

vim.o.termguicolors = true
vim.g.colors_name = "matugen"

local c = {
  -- Backgrounds
  bg             = "{{colors.background.default.hex}}",
  bg_alt         = "{{colors.surface_container.default.hex}}",
  bg_soft        = "{{colors.surface_container_highest.default.hex}}",

  -- Foregrounds
  fg             = "{{colors.on_background.default.hex}}",
  fg_dim         = "{{colors.outline.default.hex}}",

  -- Accents
  accent         = "{{colors.primary.default.hex}}",
  accent_deep    = "{{colors.primary_container.default.hex}}",
  accent_soft    = "{{palettes.primary._70.hex}}",

  tertiary       = "{{colors.tertiary.default.hex}}",
  tertiary_soft  = "{{colors.tertiary_container.default.hex}}",
  secondary      = "{{colors.secondary.default.hex}}",

  -- Harmonized Semantic Colors
  error          = "{{colors.error.default.hex}}",
  ok             = "{{colors.term_green.default.hex}}",
  warn           = "{{colors.term_yellow.default.hex}}",
  info           = "{{colors.term_blue.default.hex}}",
}

local function hi(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- Editor UI
hi("Normal", { fg = c.fg, bg = c.bg })
hi("NormalNC", { fg = c.fg, bg = c.bg })
hi("EndOfBuffer", { fg = c.bg })

hi("CursorLine", { bg = c.bg_soft })
hi("CursorColumn", { bg = c.bg_soft })

hi("LineNr", { fg = c.fg_dim })
hi("CursorLineNr", { fg = c.accent, bold = true })

hi("VertSplit", { fg = c.bg_alt })
hi("WinSeparator", { fg = c.bg_alt })

hi("Visual", { bg = c.accent_deep, fg = c.fg })
hi("Search", { fg = c.bg, bg = c.warn, bold = true })
hi("IncSearch", { fg = c.bg, bg = c.accent, bold = true })

hi("StatusLine", { fg = c.fg, bg = c.bg_alt })
hi("StatusLineNC", { fg = c.fg_dim, bg = c.bg_alt })

hi("Pmenu", { fg = c.fg, bg = c.bg_alt })
hi("PmenuSel", { fg = c.bg, bg = c.accent, bold = true })
hi("PmenuSbar", { bg = c.bg_soft })
hi("PmenuThumb", { bg = c.accent_deep })

-- Syntax
hi("Comment", { fg = c.fg_dim, italic = true })
hi("Constant", { fg = c.tertiary })
hi("String", { fg = c.ok })
hi("Character", { fg = c.ok })
hi("Number", { fg = c.warn })
hi("Boolean", { fg = c.warn })
hi("Identifier", { fg = c.fg })
hi("Function", { fg = c.info })
hi("Statement", { fg = c.accent, bold = true })
hi("Keyword", { fg = c.accent, bold = true })
hi("Operator", { fg = c.secondary })
hi("Type", { fg = c.tertiary })
hi("StorageClass", { fg = c.tertiary })
hi("Structure", { fg = c.tertiary })
hi("PreProc", { fg = c.accent_soft })
hi("Include", { fg = c.accent_soft })
hi("Define", { fg = c.accent_soft })
hi("Special", { fg = c.accent })
hi("Todo", { fg = c.bg, bg = c.warn, bold = true })

-- Diagnostics (LSP)
hi("DiagnosticError", { fg = c.error })
hi("DiagnosticWarn", { fg = c.warn })
hi("DiagnosticInfo", { fg = c.info })
hi("DiagnosticHint", { fg = c.secondary })

hi("DiagnosticUnderlineError", { undercurl = true, sp = c.error })
hi("DiagnosticUnderlineWarn", { undercurl = true, sp = c.warn })
hi("DiagnosticUnderlineInfo", { undercurl = true, sp = c.info })
hi("DiagnosticUnderlineHint", { undercurl = true, sp = c.secondary })

-- Git
hi("DiffAdd", { fg = c.ok })
hi("DiffChange", { fg = c.warn })
hi("DiffDelete", { fg = c.error, bold = true })

-- Treesitter
hi("@comment", { link = "Comment" })
hi("@string", { link = "String" })
hi("@number", { link = "Number" })
hi("@boolean", { link = "Boolean" })
hi("@function", { fg = c.info })
hi("@method", { fg = c.info })
hi("@keyword", { fg = c.accent, bold = true })
hi("@type", { fg = c.tertiary })
hi("@variable", { fg = c.fg })
hi("@property", { fg = c.fg })
hi("@constant", { fg = c.tertiary })
hi("@operator", { fg = c.secondary })

