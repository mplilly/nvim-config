local M = {}

function M.enable()
  require("lualine").setup({
    options = {
      theme = "auto", -- follows the colorscheme
      globalstatus = vim.o.laststatus == 3,
      icons_enabled = vim.g.have_nerd_font,
    },
    sections = {
      lualine_c = { { "filename", path = 1 } }, -- relative path
      lualine_x = { "lsp_status", "filetype" },
    },
  })
end

function M.disable()
  require("lualine").hide()
  -- lualine re-runs its setup on ColorScheme, which would bring it back.
  vim.api.nvim_create_augroup("lualine", { clear = true })
end

return M

-- vim: ts=2 sts=2 sw=2 et
