-- VS Code draws a guide for every bracket pair, not only for blocks.
local BRACKET_NODES = {
  "arguments",
  "array",
  "array_pattern",
  "class_body",
  "enum_body",
  "export_clause",
  "formal_parameters",
  "interface_body",
  "named_imports",
  "object",
  "object_pattern",
  "object_type",
  "parenthesized_expression",
  "switch_body",
  "template_substitution",
  "type_arguments",
  "type_parameters",
}

return {
  "lukas-reineke/indent-blankline.nvim",
  event = "BufReadPost",
  config = function()
    require("ibl").setup({
      indent = { char = "▏", tab_char = "▏" },
      scope = {
        char = "▏",
        show_start = false,
        show_end = false,
        highlight = { "RainbowDelimiterYellow", "RainbowDelimiterViolet", "RainbowDelimiterBlue" },
        include = { node_type = { typescript = BRACKET_NODES, tsx = BRACKET_NODES, javascript = BRACKET_NODES } },
      },
    })

    -- The guide takes the colour of the bracket pair it spans, as in VS Code.
    local hooks = require("ibl.hooks")
    hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
  end,
}
