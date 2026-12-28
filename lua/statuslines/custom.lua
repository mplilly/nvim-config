-- Hand-written, no statusline plugin. The branch comes from gitsigns.
local M = {}

local modes = {
  n = "NORMAL", i = "INSERT", v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK",
  s = "SELECT", S = "S-LINE", ["\19"] = "S-BLOCK",
  c = "COMMAND", R = "REPLACE", r = "PROMPT", ["!"] = "SHELL", t = "TERMINAL",
}

function M.render()
  -- While drawing, the "current" window is the one being drawn; actual_curwin
  -- is the one that really has focus.
  local focused = vim.o.laststatus == 3
    or tonumber(vim.g.actual_curwin) == vim.api.nvim_get_current_win()
  if not focused then
    return " %<%f %h%w%m%r%=%l:%c  %P "
  end

  local mode = vim.fn.mode()
  local branch = vim.b.gitsigns_head
  return table.concat({
    "%#IncSearch# " .. (modes[mode] or mode) .. " %*",
    branch and (" " .. branch:gsub("%%", "%%%%") .. " ") or "",
    " %<%f %h%w%m%r",
    "%=",
    vim.diagnostic.status() .. " ",
    "%{&filetype}  %l:%c  %P ",
  })
end

function M.enable()
  vim.o.statusline = "%{%v:lua.require'statuslines.custom'.render()%}"
end

return M

-- vim: ts=2 sts=2 sw=2 et
