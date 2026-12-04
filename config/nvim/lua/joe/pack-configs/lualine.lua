return function()
  local lualine = require("lualine")

  vim.o.showmode = false

  lualine.setup({
    options = {
      component_separators = { left = "|", right = "|" },
      section_separators = { left = "", right = "" },
    },
    extensions = { "fzf", "quickfix" },
    sections = {
      lualine_b = {
        { "branch", separator = "" },
        { "diff", separator = "" },
        { "diagnostics", separator = "" },
      },
      lualine_c = { { "filename", path = 1 } },
      lualine_x = {
        "encoding",
        { "fileformat", symbols = { unix = "lf", dos = "crlf", mac = "cr" } },
        "filetype",
        "lsp_status",
      },
    },
  })
end
