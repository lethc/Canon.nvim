# Canon.nvim

Canon keeps the seven existing colorscheme names (`canon`, `canonl`, `canonr`,
`canon-onedark`, `canon-onelight`, `canon-github`, `canon-dark_horizon`) and adds
`canon-desktop`. Existing palette files, including the customized OneDark palette,
remain available. Rendering, options and plugin highlights now share one engine;
small profile overlays preserve the historical differences.

## Shared desktop palette

```lua
require("canon-desktop").setup({
    sync = true,
    transparent = false,
    comment_style = "italic",
    function_style = "bold,italic",
})
vim.cmd.colorscheme("canon-desktop")
```

The colorscheme reads `$XDG_STATE_HOME/hypr-theme/current.json`, defaulting to
`~/.local/state/hypr-theme/current.json`. Add palettes to the desktop theme
registry; Neovim derives syntax, diagnostics, floating windows, terminal colors
and statusline colors from the same semantic color keys. A new palette needs no
copy of the highlight engine.

An open editor follows changes within one second, including atomic file
replacement and light/dark transitions. Invalid or missing updates retain the
last valid palette. On first use without desktop state, the existing customized
OneDark palette is the fallback. No application config is rewritten on a theme
change.

Selecting another colorscheme pauses desktop synchronization. `:CanonDesktop`
or the configured `<leader>th` returns to the desktop theme. `:CanonDesktopReload`
reloads it only when already selected. The timer closes when Neovim exits.

For lualine, use a function so updates never depend on a cached palette:

```lua
theme = function()
    if vim.g.colors_name == "canon-desktop" then
        return require("canon-desktop").lualine_theme()
    end
    return "auto"
end
```

## Legacy options and extra variants

Existing `vim.g.canon_*`, `vim.g.canon_onedark_*` and the other per-theme globals
remain supported. Options are resolved each time the colorscheme is applied.
`0` still means false. The supported style categories are comments, keywords,
booleans, functions and variables, with italic/bold flags for each.

```lua
vim.g.canon_onedark_transparent = false
vim.g.canon_onedark_italic_comments = true
require("canon-onedark").setup({ transparent = false })

local variants = require("canon-onedark.colors")
variants.my_variant = vim.tbl_extend("force", variants.dark, { base00 = "#102030" })
vim.g.canon_onedark_variant = "my_variant"
vim.cmd.colorscheme("canon-onedark")
```

Unknown legacy variants report a specific error. New desktop presets should use
the shared registry instead of editing a legacy color file.

## Tests

From the repository root:

```bash
CANON_ROOT="$PWD" nvim --headless -u NONE -i NONE -l tests/desktop.lua
```

The test uses temporary desktop state and covers legacy variants, live synchronization, invalid-state recovery and the minimal statusline palette.
