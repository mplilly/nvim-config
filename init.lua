--[[ =========================================================================
  init.lua  —  Neovim 0.12+ config (vim.pack + native LSP + native completion)

  Requires: Neovim >= 0.12  (check with `nvim --version`)

  External tools to install yourself (no Mason here). On openSUSE Tumbleweed:
    lua-language-server ripgrep fd gcc git make stylua
    pipx install ruff pyright          # python: lint+format (ruff) and types (pyright)
    rustup component add rust-analyzer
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

vim.keymap.set("i", { "jk", "kj" }, "<Esc>", { desc = "Leave insert mode" })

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

-- [[ Build hooks for plugins that compile something ]]
-- vim.pack has no `build=` key; we react to install/update via PackChanged.
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("pack-build-hooks", { clear = true }),
  callback = function(ev)
    local spec = ev.data.spec
    if not spec or ev.data.kind == "delete" then
      return
    end
    if spec.name == "nvim-treesitter" then
      -- On first install the plugin isn't loaded yet, so :TSUpdate doesn't exist.
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    elseif spec.name == "telescope-fzf-native.nvim" then
      vim.system({ "make" }, { cwd = ev.data.path })
    end
  end,
})

-- Colorscheme
vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = 'catppuccin' },
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/vague-theme/vague.nvim",
  "https://github.com/jnurmine/Zenburn",
  "https://github.com/blazkowolf/gruber-darker.nvim",
})
require("catppuccin").setup({ flavour = "mocha" })
vim.cmd.colorscheme("vague")
vim.api.nvim_set_hl(0, "MatchParen", { bold = true, underline = true, fg = "#ff9e64" })
