return function()
  if vim.g.have_nerd_font then
    local icons = require("mini.icons")
    local glyph, hl = icons.get("extension", "lua")
    icons.setup({
      file = {
        ["init.lua"] = { glyph = glyph, hl = hl },
      },
    })
    icons.mock_nvim_web_devicons()
  end
end
