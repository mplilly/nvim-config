-- Radley Lewis's hand-written statusline, from the last nvim-lite commit before
-- he moved to lualine. His repo has no license, so nothing is copied here:
-- vim.pack fetches that commit and this file runs the statusline section of it.
local M = {}
local commit = "f639ec44de6c2e0f7caafa1b16063f89a7e2a760"
local chunk

local function load_section()
  vim.pack.add({ { src = "https://github.com/radleylewis/nvim-lite", version = commit } }, {
    load = function() end, -- only the file is needed; don't add it to runtimepath
  })
  local path = vim.pack.get({ "nvim-lite" }, { info = false })[1].path .. "/init.lua"
  local lines, inside = {}, false
  for line in io.lines(path) do
    inside = inside or line:match("^%-%- STATUSLINE") ~= nil
    if inside then
      lines[#lines + 1] = line
    end
    if line:match("^setup_dynamic_statusline%(%)") then
      break
    end
  end
  return assert(loadstring(table.concat(lines, "\n"), "@radley-statusline"))
end

function M.enable()
  chunk = chunk or load_section()
  local group = vim.api.nvim_create_augroup("radley-statusline", { clear = true })

  -- His autocommands have no group; give them one so they can be removed.
  local create = vim.api.nvim_create_autocmd
  vim.api.nvim_create_autocmd = function(event, opts)
    opts.group = group
    return create(event, opts)
  end
  local ok, err = pcall(chunk)
  vim.api.nvim_create_autocmd = create
  assert(ok, err)

  if vim.fn.has("win32") == 1 then -- his version needs a Unix shell
    _G.git_branch = function()
      return vim.b.gitsigns_head and (" \u{e725} " .. vim.b.gitsigns_head .. " ") or ""
    end
  end

  create("ColorScheme", {
    group = group,
    callback = function()
      vim.api.nvim_set_hl(0, "StatusLineBold", { bold = true })
    end,
  })

  -- It normally appears as you move between windows; draw the open ones now.
  local current = vim.api.nvim_get_current_win()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    vim.api.nvim_win_call(win, function()
      vim.api.nvim_exec_autocmds(win == current and "WinEnter" or "WinLeave", { group = group })
    end)
  end
end

function M.disable()
  vim.api.nvim_create_augroup("radley-statusline", { clear = true })
end

return M

-- vim: ts=2 sts=2 sw=2 et
