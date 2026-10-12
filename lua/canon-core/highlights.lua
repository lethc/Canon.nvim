local M = {}

local function color(value)
    if value == nil or value:upper() == "NONE" then
        return nil
    end
    return value
end

function M.highlight(groups)
    for _, group in ipairs(groups) do
        local spec = { fg = color(group.fg), bg = color(group.bg), sp = color(group.guisp) }
        -- Some historical definitions put the style at index 1 instead of `gui`.
        for token in (group.gui or group[1] or "NONE"):gmatch("[^,]+") do
            if token:upper() ~= "NONE" then
                spec[token] = true
            end
        end
        vim.api.nvim_set_hl(0, group.hg, spec)
    end
end

return M
