return function(c, cfg)
    local profile = require("canon-core.profiles.canon-onedark")(c, cfg)
    local overrides = {
        { hg = "FlashLabel", fg = c.base07, bg = c.grey, gui = "bold" },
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
