local M = {}

function M.enable()
  if not M.ready then -- snacks can only be set up once
    require("snacks").setup({ picker = { ui_select = false } })
    M.ready = true
  end
  vim.ui.select = Snacks.picker.select
end

local function pick(name, opts)
  return function()
    Snacks.picker[name](opts)
  end
end

M.actions = {
  files = pick("files"),
  grep = pick("grep"),
  word = pick("grep_word"),
  buffers = pick("buffers"),
  recent = pick("recent"),
  lines = pick("lines"),
  help = pick("help"),
  keymaps = pick("keymaps"),
  diagnostics = pick("diagnostics"),
  config = pick("files", { cwd = vim.fn.stdpath("config") }),
  resume = pick("resume"),
  pickers = pick("pickers"),

  definitions = pick("lsp_definitions"),
  references = pick("lsp_references"),
  implementations = pick("lsp_implementations"),
  type_definitions = pick("lsp_type_definitions"),
  document_symbols = pick("lsp_symbols"),
  workspace_symbols = pick("lsp_workspace_symbols"),
}

return M

-- vim: ts=2 sts=2 sw=2 et
