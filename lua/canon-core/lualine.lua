-- Lualine theme of every Canon colorscheme: all sections stay on the editor
-- background, in every mode. Read from the highlights, so it follows the variant
-- and the transparency in use.
local function color(group, key)
    local value = vim.api.nvim_get_hl(0, { name = group, link = false })[key]
    return value and ("#%06x"):format(value) or "NONE"
end

local text, muted, background = color("Normal", "fg"), color("Comment", "fg"), color("Normal", "bg")

local function sections(fg, gui)
    return {
        a = { fg = fg, bg = background, gui = gui },
        b = { fg = fg, bg = background },
        c = { fg = fg, bg = background },
    }
end

local theme = { inactive = sections(muted) }
for _, mode in ipairs({ "normal", "insert", "visual", "command", "replace", "terminal" }) do
    theme[mode] = sections(text, "bold")
end
return theme
