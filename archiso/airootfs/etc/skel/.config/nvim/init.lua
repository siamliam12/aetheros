-- AetherOS Neovim configuration (zero offline plugin failures, instant startup)

vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.ignorecase = true
opt.smartcase = true
opt.termguicolors = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.timeoutlen = 350
opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 6
opt.cursorline = true
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.smartindent = true
opt.undofile = true
opt.wrap = false

-- Matching dark slate palette tweaks on top of built-in colors
vim.cmd.colorscheme("habamax")
local hl = vim.api.nvim_set_hl
hl(0, "Normal", { bg = "NONE", fg = "#e6ecf5" })
hl(0, "NormalFloat", { bg = "#1a1f2e", fg = "#e6ecf5" })
hl(0, "CursorLine", { bg = "#1f2637" })
hl(0, "CursorLineNr", { fg = "#7dc4e4", bold = true })
hl(0, "LineNr", { fg = "#536079" })
hl(0, "Visual", { bg = "#2a354d" })
hl(0, "Search", { bg = "#7dc4e4", fg = "#141822" })
hl(0, "WinSeparator", { fg = "#2b3245" })

-- Ergonomic keymaps
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save buffer" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit window" })
map("n", "<leader>e", "<cmd>Ex<CR>", { desc = "Open netrw file explorer" })
map("n", "<C-h>", "<C-w>h", { desc = "Focus left split" })
map("n", "<C-j>", "<C-w>j", { desc = "Focus lower split" })
map("n", "<C-k>", "<C-w>k", { desc = "Focus upper split" })
map("n", "<C-l>", "<C-w>l", { desc = "Focus right split" })
map("v", "<", "<gv", { desc = "Keep selection while dedenting" })
map("v", ">", ">gv", { desc = "Keep selection while indenting" })
map("n", "<leader>bn", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bp", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

-- Highlight yanked text briefly
vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
        vim.highlight.on_yank({ timeout = 150 })
    end,
})

-- 2-space indentation for web/config filetypes
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "lua", "json", "jsonc", "yaml", "toml", "css", "html", "kdl" },
    callback = function()
        vim.opt_local.shiftwidth = 2
        vim.opt_local.tabstop = 2
    end,
})
