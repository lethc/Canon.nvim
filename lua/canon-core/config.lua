local M = {}

local function opt(prefix, key, default)
    local value = vim.g[prefix .. "_" .. key]
    if value == nil then
        return default
    end
    if value == 0 then
        return false
    end
    return value
end

local function style(italic, bold)
    if italic and bold then
        return "bold,italic"
    end
    if italic then
        return "italic"
    end
    if bold then
        return "bold"
    end
    return "NONE"
end

-- Resolve on each application, so changing an option never requires clearing caches.
function M.resolve(prefix, overrides)
    local config = {
        transparent = opt(prefix, "transparent", false),
        variant = opt(prefix, "variant", "dark"),
    }
    for _, category in ipairs({ "comment", "keyword", "boolean", "function", "variable" }) do
        config[category .. "_style"] = style(
            opt(prefix, "italic_" .. category .. "s", category == "comment"),
            opt(prefix, "bold_" .. category .. "s", false)
        )
    end
    return vim.tbl_extend("force", config, overrides or {})
end

return M
