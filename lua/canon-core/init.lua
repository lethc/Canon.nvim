local M = {}
local config = require("canon-core.config")
local highlights = require("canon-core.highlights")
local legacy_options = {}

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
            M.render(name, palette, opts, name)
        end,
    }
end

return M
