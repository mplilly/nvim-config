-- Same setup as main.
local M = {}

function M.enable()
  local telescope = require("telescope")
  telescope.setup({
    extensions = {
      ["ui-select"] = { require("telescope.themes").get_dropdown() },
    },
  })
  pcall(telescope.load_extension, "fzf") -- needs the compiled library
  telescope.load_extension("ui-select")
  -- The line above only sets vim.ui.select the first time.
  M.select = M.select or vim.ui.select
  vim.ui.select = M.select
end

local function builtin(name, opts)
  return function()
    require("telescope.builtin")[name](opts)
  end
end

M.actions = {
  files = builtin("find_files"),
  grep = builtin("live_grep"),
  word = builtin("grep_string"),
  buffers = builtin("buffers"),
  recent = builtin("oldfiles"),
  help = builtin("help_tags"),
  keymaps = builtin("keymaps"),
  diagnostics = builtin("diagnostics"),
  config = builtin("find_files", { cwd = vim.fn.stdpath("config") }),
  resume = builtin("resume"),
  pickers = builtin("builtin"),
  lines = function()
    require("telescope.builtin").current_buffer_fuzzy_find(
      require("telescope.themes").get_dropdown({ winblend = 10, previewer = false })
    )
  end,

  definitions = builtin("lsp_definitions"),
  references = builtin("lsp_references"),
  implementations = builtin("lsp_implementations"),
  type_definitions = builtin("lsp_type_definitions"),
  document_symbols = builtin("lsp_document_symbols"),
  workspace_symbols = builtin("lsp_dynamic_workspace_symbols"),
}

return M

-- vim: ts=2 sts=2 sw=2 et
