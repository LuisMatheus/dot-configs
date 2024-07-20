-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Normal mode keybindings
vim.api.nvim_set_keymap("n", "Q", "<cmd>qa!<CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "J", "mzJ`z", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<C-d>", "<C-d>zz", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<C-u>", "<C-u>zz", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "n", "nzzzv", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "N", "Nzzzv", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "C-a", ":s/\\%V\\d\\+/\\=submatch(0) + 1/<CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "C-x", ":s/\\%V\\d\\+/\\=submatch(0) - 1/<CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<A-Left>", ":bp <CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<A-Right>", ":bn <CR>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<S-s>", ":%s/\\v//g<Left><Left><Left>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "d", '"_d', { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<Del>", '"_d', { noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "<leader>bn", ":enew<cr>", { desc = "New buffer", noremap = true, silent = true })
vim.api.nvim_set_keymap("n", "p", '"0p', { desc = "New buffer", noremap = true, silent = true })

-- Visual mode keybindings
vim.api.nvim_set_keymap("x", "<", "<gv", { noremap = true, silent = true })
vim.api.nvim_set_keymap("x", ">", ">gv", { noremap = true, silent = true })
vim.api.nvim_set_keymap("x", "J", ":m '>+1<CR>gv=gv", { noremap = true, silent = true })
vim.api.nvim_set_keymap("x", "K", ":m '<-2<CR>gv=gv", { noremap = true, silent = true })
vim.api.nvim_set_keymap("x", "<S-s>", ":s/\\v/<Left>", { noremap = true, silent = true })
vim.api.nvim_set_keymap("x", "d", '"_d', { noremap = true, silent = true })
vim.api.nvim_set_keymap("x", "<Del>", '"_d', { noremap = true, silent = true })

-- Delete keybindings
vim.keymap.del("n", "<leader>ft")
vim.keymap.del("n", "<leader>fT")
vim.keymap.del("n", "<c-/>")
vim.keymap.del("n", "<c-_>")
vim.keymap.del("n", "<leader>-")
vim.keymap.del("n", "<leader>|")
vim.keymap.del("n", "<leader>`")

vim.keymap.del("t", "<esc><esc>")
vim.keymap.del("t", "<C-h>")
vim.keymap.del("t", "<C-j>")
vim.keymap.del("t", "<C-k>")
vim.keymap.del("t", "<C-l>")
vim.keymap.del("t", "<C-/>")
vim.keymap.del("t", "<c-_>")
