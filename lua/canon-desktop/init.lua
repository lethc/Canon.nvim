local M = {}
local palette = require("canon-desktop.palette")
local uv = vim.uv or vim.loop
local options = { sync = true, poll_interval = 1000 }
local timer, active, fingerprint
local initialized = false

local function fallback()
    -- Preserve the user's existing midnight palette until the desktop publishes state.
    local old = require("canon-onedark.colors").dark
    return {
        id = "canon-fallback",
        mode = "dark",
        colors = {
            background = old.base00,
            surface = old.base01,
            surfaceAlt = old.one_bg2,
            selection = old.base02,
            border = old.line,
            activeBorder = old.grey_fg,
            inactiveBorder = old.line2,
            text = old.base05,
            muted = old.grey_fg,
            accent = old.pink,
            accentHover = old.baby_pink,
            onAccent = old.black,
            red = old.red,
            orange = old.orange,
            yellow = old.yellow,
            green = old.green,
            cyan = old.cyan,
            blue = old.blue,
            purple = old.purple,
        },
    }
end

function M.stop()
    if timer then
        timer:stop()
        if not timer:is_closing() then
            timer:close()
        end
        timer = nil
    end
end

local function watch()
    if not options.sync or timer then
        return
    end
    timer = uv.new_timer()
    timer:start(
        options.poll_interval,
        options.poll_interval,
        vim.schedule_wrap(function()
            if vim.g.colors_name ~= "canon-desktop" then
                M.stop()
                return
            end
            local state, contents = palette.read(options.path)
            -- Invalid or partially written state must not replace the current valid colors.
            if state and contents ~= fingerprint then
                vim.cmd.colorscheme("canon-desktop")
            end
        end)
    )
end

local function init()
    if initialized then
        return
    end
    initialized = true
    vim.api.nvim_create_user_command("CanonDesktop", function()
        vim.cmd.colorscheme("canon-desktop")
    end, { desc = "Follow the shared desktop palette" })
    vim.api.nvim_create_user_command("CanonDesktopReload", function()
        if vim.g.colors_name == "canon-desktop" then
            vim.cmd.colorscheme("canon-desktop")
        end
    end, { desc = "Reload the active desktop palette" })
    local group = vim.api.nvim_create_augroup("CanonDesktopSync", { clear = true })
    vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = function()
            if vim.g.colors_name ~= "canon-desktop" then
                M.stop()
            else
                watch()
            end
        end,
    })
    vim.api.nvim_create_autocmd("VimLeavePre", { group = group, callback = M.stop })
end

function M.setup(opts)
    options = vim.tbl_extend("force", options, opts or {})
    assert(
        type(options.poll_interval) == "number" and options.poll_interval >= 100,
        "Canon: poll_interval must be at least 100 ms"
    )
    init()
    M.stop()
    if vim.g.colors_name == "canon-desktop" then
        watch()
    end
end

function M.colorscheme()
    init()
    local state, contents = palette.read(options.path)
    active = state or active or fallback()
    if state then
        fingerprint = contents
    end
    vim.o.background = active.mode
    local colors = palette.derive(active)
    local cfg = require("canon-core.config").resolve("canon_desktop", options)
    require("canon-core").render("canon-desktop", colors, cfg, "canon-onedark")
    local s = active.colors
    require("canon-core.highlights").highlight({
        { hg = "NormalFloat", fg = s.text, bg = s.surface },
        { hg = "FloatBorder", fg = s.border, bg = s.surface },
        { hg = "FloatTitle", fg = s.accent, bg = s.surface, gui = "bold" },
        { hg = "Visual", fg = s.text, bg = s.selection },
        { hg = "Pmenu", fg = s.text, bg = s.surface },
        { hg = "PmenuSel", fg = s.onAccent, bg = s.accent },
        { hg = "WinSeparator", fg = s.border },
        { hg = "MatchWord", fg = s.text, bg = s.selection, gui = "bold" },
        { hg = "StatusLine", fg = s.text, bg = s.background },
        { hg = "StatusLineNC", fg = s.muted, bg = s.background },
    })
    -- Historical Base16 engines inverted these two terminal globals.
    vim.g.terminal_color_background = s.background
    vim.g.terminal_color_foreground = s.text
    vim.g.canon_desktop_theme = active.id
    watch()
end

function M.current()
    return vim.deepcopy(active or fallback())
end

function M.lualine_theme()
    local s = M.current().colors
    local result = {}
    -- Keep statusline and tabline on the editor background in every mode.
    for _, mode in ipairs({ "normal", "insert", "visual", "command", "replace", "terminal" }) do
        result[mode] = {
            a = { fg = s.text, bg = s.background, gui = "bold" },
            b = { fg = s.text, bg = s.background },
            c = { fg = s.text, bg = s.background },
        }
    end
    result.inactive = {
        a = { fg = s.muted, bg = s.background },
        b = { fg = s.muted, bg = s.background },
        c = { fg = s.muted, bg = s.background },
    }
    return result
end

return M
