-- Plugin-free keymaps. Plugin keymaps live next to the plugin's setup.
local map = vim.keymap.set

-- Clear search highlight
map('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostics
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Diagnostic [Q]uickfix list' })

-- Easier terminal escape
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Window navigation: <C-h/j/k/l> come from vim-tmux-navigator (plugins/ui.lua)
-- and also move into neighbouring tmux panes.

-- System clipboard (clipboard sync is off, so these reach the + register).
-- <leader>p is the Paste-image group, hence <leader>P for system paste.
map({ 'n', 'v' }, '<leader>y', '"+y', { desc = '[Y]ank to system clipboard' })
map('n', '<leader>Y', '"+Y', { desc = '[Y]ank line to system clipboard' })
map({ 'n', 'v' }, '<leader>P', '"+p', { desc = '[P]aste from system clipboard' })

-- Restart Neovim in place (new in 0.12) — handy after editing config
-- or confirming a plugin update.
map('n', '<leader>R', '<cmd>restart<CR>', { desc = '[R]estart Neovim' })
