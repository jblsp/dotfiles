return function()
  local lualine = require("lualine")
  local tabs = require("lualine.components.tabs")
  local centered_tabs = tabs:extend()
  local user = vim.uv.os_get_passwd()
  local username = user and user.username or "?"
  local host = username .. "@" .. vim.uv.os_gethostname()
  local label_padding = 1

  local function directory()
    return vim.fs.basename(vim.fn.getcwd())
  end

  local function escape_label(label)
    return (label:gsub("%%", "%%%%"))
  end

  function centered_tabs:draw(default_highlight)
    local cwd = directory()
    local left_width = vim.fn.strdisplaywidth(host) + 2 * label_padding
    if cwd ~= "" then
      left_width = left_width + vim.fn.strdisplaywidth(cwd) + 2 * label_padding
    end
    local available_width = vim.o.columns - 2 * left_width
    self.options.max_length = math.max(1, available_width)

    while true do
      local rendered = tabs.draw(self)
      -- Lualine removes these empty separator markers after drawing its components.
      local measurable = rendered:gsub("%%Z{}%%#", "%%#")
      local ok, tabline = pcall(vim.api.nvim_eval_statusline, measurable, { use_tabline = true })
      if not ok then
        return rendered
      end
      local excess = tabline.width - available_width
      if excess <= 0 or self.options.max_length == 1 or vim.fn.tabpagenr("$") == 1 then
        local gap = math.max(0, math.floor((available_width - tabline.width) / 2))
        self.status = default_highlight .. string.rep(" ", gap) .. rendered
        return self.status
      end
      -- Lualine's length estimate excludes the ellipses it adds and counts characters rather than cells.
      self.options.max_length = math.max(1, self.options.max_length - excess)
    end
  end

  vim.o.showmode = false

  lualine.setup({
    options = {
      component_separators = { left = "|", right = "|" },
      section_separators = { left = "", right = "" },
    },
    extensions = { "fzf", "quickfix" },
    sections = {
      lualine_c = { { "filename", path = 1 } },
      lualine_x = {
        "encoding",
        { "fileformat", symbols = { unix = "lf", dos = "crlf", mac = "cr" } },
        "filetype",
        "lsp_status",
      },
    },
    tabline = {
      lualine_a = {
        {
          function()
            return escape_label(host)
          end,
          padding = label_padding,
        },
      },
      lualine_b = {
        {
          function()
            return escape_label(directory())
          end,
          padding = label_padding,
        },
      },
      lualine_c = {
        {
          centered_tabs,
          component_name = "tabs",
          mode = 1,
          separator = "",
          tabs_color = { active = { fg = "#7aa2f7", gui = "bold,underline" } },
        },
      },
    },
  })
end
