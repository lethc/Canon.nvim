return function(c, cfg)
    local profile = require("canon-core.profiles.canon-onedark")(c, cfg)
    local overrides = {
        { hg = "NormalNC", fg = c.base05, bg = c.base00 },
        { hg = "Identifier", fg = c.base08, bg = c.none, guisp = c.none, cfg.variable_style },
        { hg = "@keyword.function.tsx", fg = c.cyan, gui = cfg.function_style },
        { hg = "@variable.builtin", fg = c.base09, bg = c.none, gui = cfg.variable_style },
        { hg = "@variable.parameter", fg = c.base08, bg = c.none, gui = cfg.variable_style },
        { hg = "FlashBackdrop", fg = c.grey_fg },
    }
    for _, group in ipairs(overrides) do
        for i, original in ipairs(profile.groups) do
            if original.hg == group.hg then
                profile.groups[i] = group
            end
        end
    end
    return profile
end
