-- Options are automatically loaded before lazy.nvim startup.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Juri's workstation defaults: quiet UI, persistent state, and code first.
vim.opt.relativenumber = false
vim.opt.number = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.laststatus = 3
vim.opt.showtabline = 0
vim.opt.cmdheight = 0
vim.opt.pumheight = 12
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("state") .. "/undo"
vim.opt.confirm = true
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.shortmess:append("c")
vim.opt.fillchars = { eob = " " }
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- LazyVim/conform handles format-on-save through this flag.
vim.g.autoformat = true
vim.g.lazyvim_ts_lsp = "vtsls"
vim.g.lazyvim_python_lsp = "pyright"
vim.g.lazyvim_python_ruff = "ruff"
vim.g.lazyvim_prettier_needs_config = false

-- Keep the Python provider isolated to the notebook environment. Molten uses
-- Neovim's Python host for its remote plugin, while ordinary Python buffers
-- continue to use the existing LazyVim/Pyright/Ruff tooling.
local jupyter_python = vim.fn.stdpath("data") .. "/jupyter-venv/bin/python"
if vim.fn.executable(jupyter_python) == 1 then
  vim.g.python3_host_prog = jupyter_python
  vim.g.loaded_python3_provider = nil
  vim.env.PATH = vim.fn.fnamemodify(jupyter_python, ":h") .. ":" .. (vim.env.PATH or "")
else
  -- Preserve the previous behavior if the optional notebook environment is
  -- not present yet.
  vim.g.loaded_python3_provider = 0
end

-- These other optional providers are not installed and are not part of this workflow.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

require("config.remote_clipboard").setup()
