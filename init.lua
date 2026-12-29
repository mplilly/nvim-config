--[[ =========================================================================
  init.lua  —  statusline-test branch: options, keymaps and autocommands from
  main, plus a switcher for comparing statuslines. Works on Neovim 0.12 and 0.13.

  Run it beside the normal config, with its own plugins and state:
    git worktree add ~/.config/nvim-statusline statusline-test
    NVIM_APPNAME=nvim-statusline nvim

  <leader>ts          next statusline
  <leader>tg          one line per window <-> one global line
  :Statusline         pick from a menu
  :Statusline mini    switch by name (default custom mini lualine heirline radley)

  Each candidate is one file in lua/statuslines/. Edit it, then restart.
============================================================================ ]]

-- [[ Leader keys — must be set before plugins load ]]
vim.g.mapleader = " "
vim.g.maplocalleader = ","
vim.g.have_nerd_font = true

-- deal with 0.14 deprecations
if vim.nonnil then
  vim.F.if_nil = vim.nonnil
end

-- [[ Options ]]

-- UI
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.showmode = false
vim.opt.breakindent = true
vim.opt.smoothscroll = true
vim.opt.signcolumn = "yes"
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.inccommand = "split"
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.o.confirm = true
vim.o.winborder = "rounded"

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.o.inccommand = "split"

-- Behavior
vim.opt.undofile = true
vim.o.undolevels = 10000
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.schedule(function()
  vim.opt.clipboard = "unnamedplus"
end)

-- [[ Native completion (Neovim 0.12) ]]
vim.o.autocomplete = true -- auto-show the insert-mode completion menu as you type
vim.o.completeopt = "menu,menuone,noselect,fuzzy,popup"
vim.o.pumheight = 10
vim.o.pumborder = "rounded"

-- Indentation
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
local indent_overrides = {
  python = 4,
  rust = 4,
  c = 4,
  cpp = 4,
}
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("indent override", { clear = true }),
  pattern = vim.tbl_keys(indent_overrides),
  callback = function(ev)
    local width = indent_overrides[vim.bo[ev.buf].filetype]
    vim.bo[ev.buf].tabstop = width
    vim.bo[ev.buf].shiftwidth = width
    vim.bo[ev.buf].softtabstop = width
  end,
})
-- prose softwrap at word boundaries
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("prose-wrap", { clear = true }),
  pattern = { "markdown", "text", "org" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.showbreak = "⤷ "
  end,
})

-- [[ Basic keymaps ]]
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic [E]rror messages" })
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

vim.keymap.set("n", "<M-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<M-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<M-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<M-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })
vim.keymap.set("t", "<M-h>", "<C-\\><C-n><C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("t", "<M-l>", "<C-\\><C-n><C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("t", "<M-j>", "<C-\\><C-n><C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("t", "<M-k>", "<C-\\><C-n><C-w><C-k>", { desc = "Move focus to the upper window" })

vim.keymap.set("n", "<leader>x", "<cmd>bdelete<CR>", { desc = "Delete buffer" })

-- One call per key: only 0.13+ accepts a list of keys here.
for _, lhs in ipairs({ "jk", "kj" }) do
  vim.keymap.set("i", lhs, "<Esc>", { desc = "Leave insert mode" })
end

-- [[ Basic autocommands ]]
-- 0.13 adds TextPutPost and vim.hl.hl_op(); 0.12 only highlights yanks.
local has_put = vim.fn.exists("##TextPutPost") == 1
vim.api.nvim_create_autocmd(has_put and { "TextYankPost", "TextPutPost" } or "TextYankPost", {
  desc = "Highlight when yanking (and, on 0.13+, pasting) text",
  group = vim.api.nvim_create_augroup("highlight-yank-put", { clear = true }),
  callback = function()
    if vim.hl.hl_op then
      vim.hl.hl_op()
    else
      ---@diagnostic disable-next-line: deprecated
      vim.hl.on_yank() -- for 0.12
    end
  end,
})

-- [[ Terminal ]]

vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("terminal-insert", { clear = true }),
  callback = function()
    vim.cmd.startinsert()
  end,
})
local term = { buf = nil, win = nil }

local function toggle_terminal()
  if term.win and vim.api.nvim_win_is_valid(term.win) then
    vim.api.nvim_win_hide(term.win)
    term.win = nil
    return
  end
  vim.cmd("botright 12split")
  term.win = vim.api.nvim_get_current_win()
  if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
    vim.api.nvim_win_set_buf(term.win, term.buf) -- reuse the running shell
    vim.cmd.startinsert()
  else
    vim.cmd.terminal()
    term.buf = vim.api.nvim_get_current_buf()
  end
end

vim.keymap.set({ "n", "t" }, "<M-t>", toggle_terminal, { desc = "Toggle terminal" })

-- [[ Optional: your ported personal modules ]]
-- If you bring keymaps/options/autocommands over from your old repo, drop them
-- in lua/custom/ and they'll layer on top of the defaults above. Guarded so a
-- missing file won't break startup.
for _, mod in ipairs({ "custom.options", "custom.keymaps", "custom.autocommands" }) do
  pcall(require, mod)
end

-- ===========================================================================
-- Statusline test bench (above is main, plus a 0.12 fix for the jk/kj keymap)
-- ===========================================================================

vim.pack.add({
  -- Colorschemes: vague is main's current one; try `:colorscheme kanagawa` too
  "https://github.com/vague-theme/vague.nvim",
  "https://github.com/rebelot/kanagawa.nvim",

  -- Things for the statuslines to display: git info, filetype icons, LSP
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/folke/lazydev.nvim",

  -- The candidates that are plugins (mini.nvim also provides mini.git)
  "https://github.com/echasnovski/mini.nvim",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/rebelot/heirline.nvim",
})

vim.cmd.colorscheme("vague")

require("gitsigns").setup()
require("mini.git").setup()
require("lazydev").setup()

-- Same diagnostic icons as main; vim.diagnostic.status() uses them too.
local sev = vim.diagnostic.severity
vim.diagnostic.config({
  severity_sort = true,
  signs = vim.g.have_nerd_font and {
    text = {
      [sev.ERROR] = "󰅚 ",
      [sev.WARN] = "󰀪 ",
      [sev.INFO] = "󰋽 ",
      [sev.HINT] = "󰌶 ",
    },
  } or {},
})

-- Only the servers installed on this machine, so a missing one isn't an error.
for name, cmd in pairs({ pyright = "pyright-langserver", ruff = "ruff", lua_ls = "lua-language-server" }) do
  if vim.fn.executable(cmd) == 1 then
    vim.lsp.enable(name)
  end
end

require("statuslines").setup("mini") -- the one to start with; mini is what main uses

-- vim: ts=2 sts=2 sw=2 et
