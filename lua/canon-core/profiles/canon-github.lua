return function(c, cfg)
    local profile = require("canon-core.profiles.canon-onedark")(c, cfg)
    local overrides = {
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
    profile.links = {
        { "TreesitterContext", "CursorLine" },
        { "MatchParen", "MatchWord" },
        { "@conditional", "Conditional" },
        { "@include", "Include" },
        { "WhichKeyFloat", "NormalFloat" },
        { "TroubleSignWarning", "DiagnosticWarn" },
        { "TroubleSignHint", "DiagnosticHint" },
        { "TroubleSignOther", "DiagnosticNormal" },
        { "TroubleSignError", "DiagnosticError" },
        { "TroubleFoldIcon", "Folded" },
        { "TroubleIndent", "Comment" },
        { "MasonHighlightBlockBold", "MasonHighlightBlock" },
        { "MasonHeaderSecondary", "MasonHighlightBlock" },
        { "@lsp.type.class", "Structure" },
        { "@lsp.type.decorator", "Function" },
        { "@lsp.type.enum", "Type" },
        { "@lsp.type.enumMember", "Constant" },
        { "@lsp.type.function", "@function" },
        { "@lsp.type.interface", "Structure" },
        { "@lsp.type.macro", "@macro" },
        { "@lsp.type.method", "@function.method" },
        { "@lsp.type.namespace", "@module" },
        { "@lsp.type.parameter", "@variable.parameter" },
        { "@lsp.type.property", "@property" },
        { "@lsp.type.struct", "Structure" },
        { "@lsp.type.type", "@type" },
        { "@lsp.type.typeParamater", "Typedef" },
        { "@lsp.type.variable", "@variable" },
        { "@lsp.type.variable", "@variable" },
        { "@markup.heading.1.markdown", "markdownH1" },
        { "@markup.heading.2.markdown", "markdownH2" },
        { "@markup.heading.3.markdown", "markdownH3" },
        { "@markup.heading.4.markdown", "markdownH4" },
        { "@markup.heading.5.markdown", "markdownH5" },
        { "@markup.heading.6.markdown", "markdownH6" },
        { "@markup.heading.1.marker.markdown", "@conceal" },
        { "@markup.heading.2.marker.markdown", "@conceal" },
        { "@markup.heading.3.marker.markdown", "@conceal" },
        { "@markup.heading.4.marker.markdown", "@conceal" },
        { "@markup.heading.5.marker.markdown", "@conceal" },
        { "@markup.heading.6.marker.markdown", "@conceal" },
        { "@spell.markdown", "Normal" },
        { "markdownError", "Normal" },
        { "FzfLuaFilePart", "FzfLuaFzfNormal" },
    }
    return profile
end
