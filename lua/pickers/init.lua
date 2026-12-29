-- Switches between pickers in a running session.
-- Each candidate module returns { enable = function, actions = { name = function } }.
-- enable() may set vim.ui.select; the switcher restores Neovim's own first.
local M = {}

M.names = { "telescope", "fzf-lua", "mini", "snacks", "fff" }
M.current = nil

local native_select = vim.ui.select

-- key, action, description. Same keys as main.
local keys = {
  { "<leader>sf", "files", "[S]earch [F]iles" },
  { "<leader>sg", "grep", "[S]earch by [G]rep" },
  { "<leader>sw", "word", "[S]earch current [W]ord" },
  { "<leader><leader>", "buffers", "[ ] Find existing buffers" },
  { "<leader>s.", "recent", "[S]earch Recent Files" },
  { "<leader>/", "lines", "[/] Fuzzily search in current buffer" },
  { "<leader>sh", "help", "[S]earch [H]elp" },
  { "<leader>sk", "keymaps", "[S]earch [K]eymaps" },
  { "<leader>sd", "diagnostics", "[S]earch [D]iagnostics" },
  { "<leader>sn", "config", "[S]earch [N]eovim files" },
  { "<leader>sr", "resume", "[S]earch [R]esume" },
  { "<leader>ss", "pickers", "[S]earch [S]elect picker" },
}
local lsp_keys = {
  { "gd", "definitions", "[G]oto [D]efinition" },
  { "gr", "references", "[G]oto [R]eferences" },
  { "gI", "implementations", "[G]oto [I]mplementation" },
  { "<leader>D", "type_definitions", "Type [D]efinition" },
  { "<leader>ds", "document_symbols", "[D]ocument [S]ymbols" },
  { "<leader>ws", "workspace_symbols", "[W]orkspace [S]ymbols" },
}

function M.run(action)
  local fn = require("pickers." .. M.current).actions[action]
  if not fn then
    vim.notify(("%s has no %s picker"):format(M.current, action:gsub("_", " ")), vim.log.levels.WARN)
    return
  end
  local ok, err = pcall(fn)
  if not ok then
    vim.notify(("%s %s: %s"):format(M.current, action, err), vim.log.levels.ERROR)
  end
end

function M.use(name)
  if not vim.tbl_contains(M.names, name) then
    vim.notify("Unknown picker: " .. name, vim.log.levels.ERROR)
    return
  end
  vim.ui.select = native_select
  local ok, err = pcall(function()
    require("pickers." .. name).enable()
  end)
  if not ok then
    vim.notify(("Picker %s failed: %s"):format(name, err), vim.log.levels.ERROR)
  end
  M.current = name
  vim.cmd.redrawstatus({ bang = true })
end

function M.next()
  local i = vim.fn.index(M.names, M.current) + 1 -- index() is 0-based
  M.use(M.names[i % #M.names + 1])
  vim.api.nvim_echo({ { "picker: " .. M.current } }, false, {})
end

local function map(list, buf)
  for _, k in ipairs(list) do
    vim.keymap.set("n", k[1], function()
      M.run(k[2])
    end, { desc = k[3], buffer = buf })
  end
end

function M.setup(name)
  map(keys)
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("picker-test-lsp", { clear = true }),
    callback = function(ev)
      map(lsp_keys, ev.buf)
    end,
  })

  vim.api.nvim_create_user_command("Picker", function(cmd)
    if cmd.args ~= "" then
      M.use(cmd.args)
    else
      vim.ui.select(M.names, { prompt = "Picker" }, function(choice)
        if choice then
          M.use(choice)
        end
      end)
    end
  end, {
    nargs = "?",
    desc = "Switch picker",
    complete = function(lead)
      return vim.tbl_filter(function(n)
        return vim.startswith(n, lead)
      end, M.names)
    end,
  })
  vim.keymap.set("n", "<leader>tp", M.next, { desc = "[T]est next [P]icker" })

  M.use(name)
end

return M

-- vim: ts=2 sts=2 sw=2 et
