local root = assert(vim.env.CANON_ROOT)
vim.opt.runtimepath:prepend(root)
local state_dir = vim.fn.tempname()
vim.fn.mkdir(state_dir .. "/hypr-theme", "p")
vim.fn.mkdir(state_dir .. "/nvim", "p")
vim.env.XDG_STATE_HOME = state_dir
local path = state_dir .. "/hypr-theme/current.json"

local function hex(value)
	return tonumber(value:sub(2), 16)
end
local function hl(name)
	return vim.api.nvim_get_hl(0, { name = name, link = false })
end
local function publish(state)
	vim.fn.writefile({ vim.json.encode(state) }, path .. ".new")
	assert(vim.uv.fs_rename(path .. ".new", path))
end

for _, name in ipairs({
	"canon",
	"canonl",
	"canonr",
	"canon-onedark",
	"canon-onelight",
	"canon-github",
	"canon-dark_horizon",
}) do
	vim.cmd.colorscheme(name)
	assert(vim.g.colors_name == name)
	local color = require(name .. ".colors").dark
	assert(hl("Normal").bg == hex(color.base00 or color.bg))
	local light = name == "canonl" or name == "canon-onelight"
	assert(vim.o.background == (light and "light" or "dark"))
	assert(hl("CursorLine").bg ~= hl("Normal").bg and hl("CursorLineSign").bg == hl("CursorLine").bg)
	local bar = dofile(root .. "/lua/lualine/themes/" .. name .. ".lua")
	for _, mode in ipairs({ "normal", "insert", "visual", "command", "replace", "terminal", "inactive" }) do
		for _, section in ipairs({ "a", "b", "c" }) do
			assert(hex(bar[mode][section].bg) == hl("Normal").bg)
		end
	end
end

vim.g.canon_onedark_transparent = 1
vim.g.canon_onedark_bold_functions = 1
vim.g.canon_onedark_italic_functions = 0
vim.cmd.colorscheme("canon-onedark")
assert(hl("Normal").bg == nil)
assert(hl("Function").bold and not hl("Function").italic)
vim.g.canon_onedark_transparent = 0
vim.g.canon_onedark_bold_functions = 0
vim.cmd.colorscheme("canon-onedark")
assert(hl("Normal").bg ~= nil and not hl("Function").bold)

local variants = require("canon-onedark.colors")
variants.test_variant = vim.deepcopy(variants.dark)
variants.test_variant.base00 = "#102030"
vim.g.canon_onedark_variant = "test_variant"
vim.cmd.colorscheme("canon-onedark")
assert(hl("Normal").bg == hex("#102030"))
vim.g.canon_onedark_variant = "missing_variant"
assert(not pcall(vim.cmd.colorscheme, "canon-onedark"))
vim.g.canon_onedark_variant = "dark"
require("canon-onedark").setup({ transparent = true })
vim.cmd.colorscheme("canon-onedark")
assert(hl("Normal").bg == nil)
require("canon-onedark").setup({})

local desktop = require("canon-desktop")
desktop.setup({ poll_interval = 100, function_style = "bold,italic" })
local initial = desktop.current()
initial.id = "test-midnight"
publish(initial)
vim.cmd.colorscheme("canon-desktop")
assert(require("canon-desktop.palette").path() == path)
assert(vim.g.canon_desktop_theme == "test-midnight")
assert(hl("Normal").bg == hex(initial.colors.background))
assert(hl("Function").bold and hl("Function").italic)
assert(vim.g.terminal_color_background == initial.colors.background)
assert(vim.g.terminal_color_foreground == initial.colors.text)
local lualine
if vim.env.CANON_LUALINE_ROOT then
	vim.opt.runtimepath:append(vim.env.CANON_LUALINE_ROOT)
	lualine = require("lualine")
	lualine.setup({
		options = {
			theme = function()
				if vim.g.colors_name == "canon-desktop" then
					return desktop.lualine_theme()
				end
				return "auto"
			end,
		},
	})
	assert(hl("lualine_a_normal").bg == hex(initial.colors.background))
end

-- Atomic replacement must update an already open editor, including light mode.
local next_theme = vim.deepcopy(initial)
next_theme.id, next_theme.mode = "test-daylight", "light"
next_theme.colors.background = "#f8f0e8"
next_theme.colors.text = "#302438"
next_theme.colors.accent = "#805080"
next_theme.colors.onAccent = "#fffaff"
next_theme.colors.selection = "#dfd0e8"
publish(next_theme)
assert(vim.wait(2000, function()
	return vim.g.canon_desktop_theme == "test-daylight"
end, 20))
assert(vim.o.background == "light")
assert(hl("Normal").bg == hex("#f8f0e8"))
assert(hl("PmenuSel").fg == hex("#fffaff"))
assert(hl("Visual").bg == hex("#dfd0e8"))
assert(desktop.lualine_theme().normal.a.bg == "#f8f0e8")
if lualine then
	assert(hl("lualine_a_normal").bg == hex("#f8f0e8"))
end

-- A partially written file or invalid semantic color retains the valid palette.
vim.fn.writefile({ "{" }, path)
vim.wait(250)
assert(vim.g.canon_desktop_theme == "test-daylight")
local bad = vim.deepcopy(next_theme)
bad.colors.accent = "not-a-color"
publish(bad)
vim.wait(250)
assert(vim.g.canon_desktop_theme == "test-daylight")

-- Choosing a local alternative is respected until the user returns to desktop.
vim.cmd.colorscheme("canon-github")
next_theme.id = "test-third-palette"
next_theme.colors.accent = "#246060"
publish(next_theme)
vim.wait(250)
assert(vim.g.colors_name == "canon-github")
vim.cmd("CanonDesktop")
assert(vim.g.canon_desktop_theme == "test-third-palette")
assert(desktop.lualine_theme().normal.a.bg == "#f8f0e8")

desktop.stop()
vim.fn.delete(state_dir, "rf")
print(
	"PASS: legacy aliases/options, custom variants, semantic desktop palettes, live atomic changes, invalid-state recovery, local alternatives"
)
vim.cmd.qa()
