local M = {}

local required = {
    "background",
    "surface",
    "surfaceAlt",
    "selection",
    "border",
    "activeBorder",
    "inactiveBorder",
    "text",
    "muted",
    "accent",
    "accentHover",
    "onAccent",
    "red",
    "orange",
    "yellow",
    "green",
    "cyan",
    "blue",
    "purple",
}

function M.path()
    local state = vim.env.XDG_STATE_HOME
    if not state or state == "" then
        state = vim.fn.expand("~/.local/state")
    end
    return state .. "/hypr-theme/current.json"
end

function M.read(path)
    local file = io.open(path or M.path(), "r")
    if not file then
        return nil, "desktop state is not available yet"
    end
    local contents = file:read("*a")
    file:close()
    local ok, state = pcall(vim.json.decode, contents)
    if not ok or type(state) ~= "table" or type(state.colors) ~= "table" then
        return nil, "invalid desktop palette JSON"
    end
    if state.mode ~= "dark" and state.mode ~= "light" then
        return nil, "invalid desktop mode"
    end
    for _, key in ipairs(required) do
        local value = state.colors[key]
        if type(value) ~= "string" or not value:match("^#%x%x%x%x%x%x$") then
            return nil, "invalid desktop color: " .. key
        end
    end
    return state, contents
end

local function blend(a, b, amount)
    local channels = {}
    for index = 1, 3 do
        local first = tonumber(a:sub(index * 2, index * 2 + 1), 16)
        local second = tonumber(b:sub(index * 2, index * 2 + 1), 16)
        channels[index] = math.floor(first + (second - first) * amount + 0.5)
    end
    return ("#%02x%02x%02x"):format(unpack(channels))
end

-- Semantic desktop colors produce the existing Base16/plugin vocabulary once.
function M.derive(state)
    local s = state.colors
    local c = {
        none = "NONE",
        white = s.text,
        darker_black = s.background,
        black = s.background,
        black2 = s.surface,
        one_bg = s.surface,
        one_bg2 = s.surfaceAlt,
        one_bg3 = s.selection,
        grey = s.border,
        grey_fg = s.muted,
        grey_fg2 = s.muted,
        light_grey = s.muted,
        red = s.red,
        baby_pink = s.accentHover,
        pink = s.accent,
        line = s.border,
        line2 = s.inactiveBorder,
        green = s.green,
        vibrant_green = s.green,
        nord_blue = s.blue,
        blue = s.blue,
        yellow = s.yellow,
        sun = s.yellow,
        purple = s.purple,
        dark_purple = s.purple,
        teal = s.cyan,
        orange = s.orange,
        cyan = s.cyan,
        statusline_bg = s.surface,
        lightbg = s.surfaceAlt,
        pmenu_bg = s.accent,
        folder_bg = s.accent,
        base00 = s.background,
        base01 = s.surface,
        base02 = s.selection,
        base03 = s.muted,
        base04 = s.muted,
        base05 = s.text,
        base06 = s.text,
        base07 = s.text,
        base08 = s.red,
        base09 = s.orange,
        base0A = s.yellow,
        base0B = s.green,
        base0C = s.cyan,
        base0D = s.blue,
        base0E = s.purple,
        base0F = s.accentHover,
        special1 = s.text,
        special2 = s.surfaceAlt,
    }
    c.light_red = blend(s.surface, s.red, 0.12)
    c.light_red2 = blend(s.surface, s.red, 0.20)
    c.light_green = blend(s.surface, s.green, 0.12)
    c.light_green2 = blend(s.surface, s.green, 0.20)
    c.light_green3 = blend(s.surface, s.green, 0.40)
    return c
end

return M
