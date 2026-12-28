-- heirline provides no default line, so this one is built from its parts.
local M = {}

local function build()
  local conditions = require("heirline.conditions")
  local sev = vim.diagnostic.severity

  local mode_names = {
    n = "NORMAL", i = "INSERT", v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK",
    s = "SELECT", S = "S-LINE", ["\19"] = "S-BLOCK",
    c = "COMMAND", R = "REPLACE", r = "PROMPT", ["!"] = "SHELL", t = "TERMINAL",
  }
  local mode_colors = {
    n = "blue", i = "green", c = "orange", R = "red", r = "red", t = "green",
  }

  local mode = {
    condition = conditions.is_active,
    init = function(self)
      self.mode = vim.fn.mode()
    end,
    provider = function(self)
      return " " .. (mode_names[self.mode] or self.mode) .. " "
    end,
    hl = function(self)
      return { fg = "bg", bg = mode_colors[self.mode] or "purple", bold = true }
    end,
  }

  local file = {
    init = function(self)
      self.path = vim.api.nvim_buf_get_name(0)
    end,
    {
      condition = function()
        return vim.g.have_nerd_font
      end,
      init = function(self)
        local name = vim.fn.fnamemodify(self.path, ":t")
        self.icon, self.color = require("nvim-web-devicons").get_icon_color(name, nil, { default = true })
      end,
      provider = function(self)
        return " " .. self.icon
      end,
      hl = function(self)
        return { fg = self.color }
      end,
    },
    -- Shows the relative path, or just the file name when space runs out.
    { flexible = 2, { provider = " %f" }, { provider = " %t" } },
    { provider = " %h%w%m%r" },
  }

  local git = {
    condition = conditions.is_git_repo,
    init = function(self)
      self.status = vim.b.gitsigns_status_dict
    end,
    {
      provider = function(self)
        return (vim.g.have_nerd_font and "  " or " ") .. self.status.head
      end,
      hl = { fg = "purple" },
    },
    {
      provider = function(self)
        local n = self.status.added or 0
        return n > 0 and " +" .. n
      end,
      hl = { fg = "green" },
    },
    {
      provider = function(self)
        local n = self.status.changed or 0
        return n > 0 and " ~" .. n
      end,
      hl = { fg = "orange" },
    },
    {
      provider = function(self)
        local n = self.status.removed or 0
        return n > 0 and " -" .. n
      end,
      hl = { fg = "red" },
    },
    { provider = " " },
  }

  local diagnostics = {
    condition = conditions.has_diagnostics,
    -- Click to list them.
    on_click = {
      name = "heirline_diagnostics",
      callback = function()
        vim.diagnostic.setloclist()
      end,
    },
  }
  for _, d in ipairs({ { "ERROR", "red" }, { "WARN", "orange" }, { "INFO", "blue" }, { "HINT", "green" } }) do
    table.insert(diagnostics, {
      provider = function()
        local n = vim.diagnostic.count(0)[sev[d[1]]] or 0
        return n > 0 and ("%s:%d "):format(d[1]:sub(1, 1), n)
      end,
      hl = { fg = d[2] },
    })
  end

  local lsp = {
    condition = conditions.lsp_attached,
    provider = function()
      local names = vim.tbl_map(function(client)
        return client.name
      end, vim.lsp.get_clients({ bufnr = 0 }))
      return "[" .. table.concat(names, " ") .. "] "
    end,
  }

  return {
    hl = function()
      return conditions.is_active() and "StatusLine" or "StatusLineNC"
    end,
    mode,
    git,
    file,
    { provider = "%=" },
    diagnostics,
    -- Dropped first in a narrow window.
    { flexible = 1, lsp, { provider = "" } },
    { provider = "%{&filetype}  %l:%c  %P " },
  }
end

-- Take colors from the colorscheme, so this works with any of them.
local function colors()
  local get = require("heirline.utils").get_highlight
  return {
    bg = get("Normal").bg or "NONE",
    red = get("DiagnosticError").fg,
    orange = get("DiagnosticWarn").fg,
    blue = get("Function").fg,
    green = get("String").fg,
    purple = get("Statement").fg,
  }
end

function M.enable()
  require("heirline").setup({ statusline = build(), opts = { colors = colors } })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("heirline-colors", { clear = true }),
    callback = function()
      require("heirline.utils").on_colorscheme(colors)
    end,
  })
end

function M.disable()
  vim.api.nvim_create_augroup("heirline-colors", { clear = true })
  vim.api.nvim_create_augroup("Heirline_update_autocmds", { clear = true })
end

return M

-- vim: ts=2 sts=2 sw=2 et
