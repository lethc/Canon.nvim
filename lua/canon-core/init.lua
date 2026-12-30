local M = {}
local config = require("canon-core.config")
local highlights = require("canon-core.highlights")
local legacy_options = {}

-- Light or dark, from the brightness of the palette's own background.
local function mode(palette)
    local color = palette.base00 or palette.bg
    local red, green, blue = color:match("^#(%x%x)(%x%x)(%x%x)$")
    if not red then
        return "dark"
    end
    local brightness = 0.299 * tonumber(red, 16) + 0.587 * tonumber(green, 16) + 0.114 * tonumber(blue, 16)
    return brightness > 127 and "light" or "dark"
end

function M.render(name, palette, options, profile)
    vim.cmd("highlight clear")
    if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
    end
    vim.o.termguicolors = true
    vim.g.colors_name = name
    local data = require("canon-core.profiles." .. profile)(palette, options)
    for index, value in pairs(data.terminal) do
        vim.g["terminal_color_" .. index] = value
    end
    highlights.highlight(data.groups)
    for _, link in ipairs(data.links) do
        vim.api.nvim_set_hl(0, link[1], { link = link[2] })
    end
end

function M.legacy(name)
    return {
        setup = function(options)
            legacy_options[name] = options or {}
        end,
        colorscheme = function()
            local opts = config.resolve(name:gsub("-", "_"), legacy_options[name])
            local variants = require(name .. ".colors")
            local palette = variants[opts.variant]
            if type(palette) ~= "table" then
                error(("Canon: unknown variant %q for %s"):format(tostring(opts.variant), name))
            end
            -- Changing 'background' reloads the active colorscheme, so forget it first.
            vim.g.colors_name = nil
            vim.o.background = mode(palette)
            M.render(name, palette, opts, name)
        end,
    }
end

return M
