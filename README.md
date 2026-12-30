# Canon.nvim

A collection of eight Neovim themes that share one engine: five dark, two light, and `canon-desktop`, which takes its colors from the desktop and follows them while Neovim is open.

![A Rust file next to a Python file with canon-desktop](assets/canon-desktop.png)

| Completion | Live grep |
|---|---|
| ![The completion menu over a Lua file](assets/completion.png) | ![Telescope live grep with its preview](assets/search.png) |

## Themes

| `canon` | `canonr` |
|---|---|
| ![canon, gray and muted blue](assets/canon.png) | ![canonr, red and violet on black](assets/canonr.png) |
| **`canon-onedark`** | **`canon-dark_horizon`** |
| ![canon-onedark, pink and blue on dark violet](assets/canon-onedark.png) | ![canon-dark_horizon, turquoise and pink on black](assets/canon-dark_horizon.png) |
| **`canon-github`** | **`canonl`** |
| ![canon-github, on the dark gray of GitHub](assets/canon-github.png) | ![canonl, light gray](assets/canonl.png) |
| **`canon-onelight`** | |
| ![canon-onelight, almost white](assets/canon-onelight.png) | |

With lualine and its `auto` theme, the status line uses the background of the editor in all of them.

The screenshots use [my Neovim configuration](https://github.com/lethc/nvim-dotfiles).

## Installation

It needs a terminal with true color. With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
    "lethc/Canon.nvim",
    lazy = false,
    priority = 1000,
    config = function()
        vim.cmd.colorscheme("canon-onedark")
    end,
}
```

## Following the desktop: `canon-desktop`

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
last valid palette. Without desktop state it uses the `canon-onedark` palette. No application config is rewritten on a theme
change.

Selecting another colorscheme pauses desktop synchronization. `:CanonDesktop`
returns to the desktop theme. `:CanonDesktopReload`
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

## Options and extra variants

Each theme reads its own globals: `vim.g.canon_*`, `vim.g.canon_onedark_*` and so
on. Options are resolved each time the colorscheme is applied.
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

Unknown variants report a specific error. New desktop presets should use
the shared registry instead of editing a color file.

## Tests

From the repository root:

```bash
CANON_ROOT="$PWD" nvim --headless -u NONE -i NONE -l tests/desktop.lua
```

The test uses temporary desktop state and covers legacy variants, live synchronization, invalid-state recovery and the minimal statusline palette.

## Credits

Canon started from [mellow.nvim](https://github.com/mellow-theme/mellow.nvim). The palettes of `canon-onelight`, `canon-github` and `canon-dark_horizon`, and the original one of `canon-onedark`, come from [base46](https://github.com/NvChad/base46), by NvChad.

## License

[MIT](LICENSE). The file keeps the notices of the projects above.
