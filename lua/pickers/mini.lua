-- mini.pick has the core pickers; mini.extra adds the rest.
local M = {}

function M.enable()
  require("mini.pick").setup()
  require("mini.extra").setup()
  vim.ui.select = MiniPick.ui_select
end

local function pick(name, local_opts, opts)
  return function()
    (MiniPick.builtin[name] or MiniExtra.pickers[name])(local_opts, opts)
  end
end

M.actions = {
  files = pick("files"),
  grep = pick("grep_live"),
  word = function()
    MiniPick.builtin.grep({ pattern = vim.fn.expand("<cword>") })
  end,
  buffers = pick("buffers"),
  recent = pick("oldfiles"),
  lines = pick("buf_lines", { scope = "current" }),
  help = pick("help"),
  keymaps = pick("keymaps"),
  diagnostics = pick("diagnostic"),
  config = pick("files", nil, { source = { cwd = vim.fn.stdpath("config") } }),
  resume = pick("resume"),
  -- mini has no list of its pickers, so build one.
  pickers = function()
    local names = vim.list_extend(vim.tbl_keys(MiniPick.builtin), vim.tbl_keys(MiniExtra.pickers))
    table.sort(names)
    local choice = MiniPick.start({ source = { items = names, name = "Pickers", choose = function() end } })
    if choice then
      vim.api.nvim_feedkeys(":Pick " .. choice, "n", false) -- some need arguments
    end
  end,

  definitions = pick("lsp", { scope = "definition" }),
  references = pick("lsp", { scope = "references" }),
  implementations = pick("lsp", { scope = "implementation" }),
  type_definitions = pick("lsp", { scope = "type_definition" }),
  document_symbols = pick("lsp", { scope = "document_symbol" }),
  workspace_symbols = pick("lsp", { scope = "workspace_symbol_live" }),
}

return M

-- vim: ts=2 sts=2 sw=2 et
