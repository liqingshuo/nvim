local opts = { noremap = true, silent = true }
local term_opts = { silent = true }
local nore_opts = { noremap = true }

-- Shorten function name
local keymap = vim.api.nvim_set_keymap

-- Modes
--   normal_mode = "n",
--   insert_mode = "i",
--   visual_mode = "v",
--   visual_block_mode = "x",
--   term_mode = "t",
--   command_mode = "c",

-- Normal --
-- Better window navigation
keymap("n", "<c-h>", "<C-w>h", term_opts)
keymap("n", "<c-j>", "<C-w>j", term_opts)
keymap("n", "<c-k>", "<C-w>k", term_opts)
keymap("n", "<c-l>", "<C-w>l", term_opts)
-- nohlsearch, my first mapping
keymap("n", "<Leader>nl", ":nohlsearch<CR>", opts)
-- display line move
keymap("n", "j", "gj", opts)
keymap("n", "k", "gk", opts)
-- fast line move
keymap("n", "J", "5j", term_opts)
keymap("n", "K", "5k", term_opts)
-- nav buffers
keymap("n", "H", ":lua require('user.utils.buffer').nav(-1)<CR>", term_opts)
keymap("n", "L", ":lua require('user.utils.buffer').nav(1)<CR>", term_opts)
-- mark when search
keymap("n", "/", "ms/", nore_opts)
keymap("n", "?", "ms?", nore_opts)
-- map `; to two older position in change list
keymap("n", "`;", "2g;", opts)
-- Resize with arrows
keymap("n", "<C-Down>", ":resize -2<CR>", opts)
keymap("n", "<C-Up>", ":resize +2<CR>", opts)
keymap("n", "<C-Left>", ":vertical resize -2<CR>", opts)
keymap("n", "<C-Right>", ":vertical resize +2<CR>", opts)
-- replace current word with yanked
keymap("n", "cp", ":set opfunc=ChangePaste<CR>g@", term_opts)

-- Visual --

-- Visual Block --
keymap("x", "j", "gj", opts)
keymap("x", "k", "gk", opts)
-- fast line move
keymap("x", "J", "5j", term_opts)
keymap("x", "K", "5k", term_opts)

-- Insert mode
-- disable <F1> on insert mode
keymap("i", "<F1>", "<C-o>:echo<CR>", opts)
-- upper last word in insert mode
keymap("i", "<C-u>", "<Esc>vawUea", opts)
-- bash like move on insert mode
keymap("i", "<C-e>", "<Esc>A", opts)
keymap("i", "<C-a>", "<Esc>I", opts)
keymap("i", "<C-f>", "<Right>", opts)
keymap("i", "<C-b>", "<Left>", opts)
-- start a new line on insert mode
keymap("i", "<C-n>", "<Esc>o", opts)
-- Esc
keymap("i", "<C-;>", "<Esc>", opts)

-- Command --
-- bash like move on command mode
keymap("c", "<C-a>", "<Home>", opts)
keymap("c", "<C-f>", "<Right>", opts)
keymap("c", "<C-b>", "<Left>", opts)

-- Terminal --

-- custom function
vim.cmd [[
function! ChangePaste(type, ...)
    silent exe "normal! `[v`]\"_c"
    silent exe "normal! p"
endfunction
]]
