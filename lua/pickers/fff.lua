-- Files and grep only, so the other keys report that there is no such picker.
-- vim.ui.select stays Neovim's own.
local M = {}

function M.enable()
  vim.g.fff = { lazy_sync = true } -- don't index until the first search
  require("fff")
end

M.actions = {
  files = function()
    require("fff").find_files()
  end,
  grep = function()
    require("fff").live_grep()
  end,
  word = function()
    require("fff").live_grep_under_cursor()
  end,
  config = function()
    require("fff").find_files({ cwd = vim.fn.stdpath("config") })
  end,
  resume = function()
    require("fff").resume()
  end,
}

return M

-- vim: ts=2 sts=2 sw=2 et
