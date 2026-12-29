local M = {}

function M.enable()
  if vim.fn.executable("fzf") == 0 then
    error("the fzf program is not installed", 0)
  end
  -- { "telescope" } as the first item would copy Telescope's look and keys.
  require("fzf-lua").setup({})
  vim.ui.select = require("fzf-lua.providers.ui_select").ui_select
end

local function fzf(name, opts)
  return function()
    require("fzf-lua")[name](opts)
  end
end

M.actions = {
  files = fzf("files"),
  grep = fzf("live_grep"),
  word = fzf("grep_cword"),
  buffers = fzf("buffers"),
  recent = fzf("oldfiles"),
  lines = fzf("blines"),
  help = fzf("helptags"),
  keymaps = fzf("keymaps"),
  diagnostics = fzf("diagnostics_workspace"),
  config = fzf("files", { cwd = vim.fn.stdpath("config") }),
  resume = fzf("resume"),
  pickers = fzf("builtin"),

  definitions = fzf("lsp_definitions"),
  references = fzf("lsp_references"),
  implementations = fzf("lsp_implementations"),
  type_definitions = fzf("lsp_typedefs"),
  document_symbols = fzf("lsp_document_symbols"),
  workspace_symbols = fzf("lsp_live_workspace_symbols"),
}

return M

-- vim: ts=2 sts=2 sw=2 et
