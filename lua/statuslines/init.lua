-- Switches between statuslines in a running session.
-- Each candidate module returns { enable = function, disable = function? }.
local M = {}

M.names = { "default", "custom", "mini", "lualine", "heirline", "radley" }
M.current = nil

-- Back to Neovim's own statusline, with no window-local overrides.
local function reset()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    vim.api.nvim_set_option_value("statusline", "", { scope = "local", win = win })
  end
  vim.cmd("set statusline&")
end

function M.use(name)
  if not vim.tbl_contains(M.names, name) then
    vim.notify("Unknown statusline: " .. name, vim.log.levels.ERROR)
    return
  end
  if M.current then
    local old = require("statuslines." .. M.current)
    if old.disable then
      old.disable()
    end
  end
  reset()
  M.current = name
  local ok, err = pcall(function()
    require("statuslines." .. name).enable()
  end)
  if not ok then
    reset()
    vim.notify(("Statusline %s failed: %s"):format(name, err), vim.log.levels.ERROR)
  end
  vim.cmd.redrawstatus({ bang = true })
end

function M.next()
  local i = vim.fn.index(M.names, M.current) + 1 -- index() is 0-based
  M.use(M.names[i % #M.names + 1])
  vim.api.nvim_echo({ { "statusline: " .. M.current } }, false, {})
end

function M.toggle_global()
  vim.o.laststatus = vim.o.laststatus == 3 and 2 or 3
  M.use(M.current) -- lualine only reads this at setup
end

function M.setup(name)
  vim.o.laststatus = 2
  vim.g.qf_disable_statusline = 1 -- let the candidate draw the quickfix window

  -- Neovim remembers window-local options per buffer, so a hidden buffer would
  -- otherwise bring radley's statusline back after switching to another one.
  vim.api.nvim_create_autocmd("BufWinEnter", {
    group = vim.api.nvim_create_augroup("statusline-test", { clear = true }),
    callback = function()
      if M.current ~= "radley" then
        vim.api.nvim_set_option_value("statusline", "", { scope = "local", win = 0 })
      end
    end,
  })

  vim.api.nvim_create_user_command("Statusline", function(cmd)
    if cmd.args ~= "" then
      M.use(cmd.args)
    else
      vim.ui.select(M.names, { prompt = "Statusline" }, function(choice)
        if choice then
          M.use(choice)
        end
      end)
    end
  end, {
    nargs = "?",
    desc = "Switch statusline",
    complete = function(lead)
      return vim.tbl_filter(function(n)
        return vim.startswith(n, lead)
      end, M.names)
    end,
  })
  vim.keymap.set("n", "<leader>ts", M.next, { desc = "[T]est next [S]tatusline" })
  vim.keymap.set("n", "<leader>tg", M.toggle_global, { desc = "[T]oggle [G]lobal statusline" })

  M.use(name)
end

return M

-- vim: ts=2 sts=2 sw=2 et
