-- mini.statusline, configured as on main.
local M = {}

function M.enable()
  local statusline = require("mini.statusline")
  statusline.setup({ use_icons = vim.g.have_nerd_font })
  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_location = function()
    return "%2l:%-2v"
  end
end

function M.disable()
  vim.api.nvim_create_augroup("MiniStatusline", { clear = true })
end

return M

-- vim: ts=2 sts=2 sw=2 et
