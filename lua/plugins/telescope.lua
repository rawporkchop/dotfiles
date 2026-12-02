-- Telescope: fuzzy finder for files, grep, help, LSP results, ...

local specs = {
  gh('nvim-telescope/telescope.nvim'),
  gh('nvim-telescope/telescope-ui-select.nvim'),
}
-- Native sorter needs `make` (built by the hook in config/pack.lua)
if vim.fn.executable('make') == 1 then table.insert(specs, gh('nvim-telescope/telescope-fzf-native.nvim')) end
vim.pack.add(specs)

local telescope = require('telescope')
telescope.setup({
  extensions = {
    ['ui-select'] = { require('telescope.themes').get_dropdown() },
  },
})
pcall(telescope.load_extension, 'fzf')
pcall(telescope.load_extension, 'ui-select')

local b = require('telescope.builtin')
local map = vim.keymap.set

map('n', '<leader>sh', b.help_tags, { desc = '[S]earch [H]elp' })
map('n', '<leader>sk', b.keymaps, { desc = '[S]earch [K]eymaps' })
map('n', '<leader>sf', b.find_files, { desc = '[S]earch [F]iles' })
map('n', '<leader>ss', b.builtin, { desc = '[S]earch [S]elect Telescope' })
map({ 'n', 'v' }, '<leader>sw', b.grep_string, { desc = '[S]earch current [W]ord' })
map('n', '<leader>sg', b.live_grep, { desc = '[S]earch by [G]rep' })
map('n', '<leader>sd', b.diagnostics, { desc = '[S]earch [D]iagnostics' })
map('n', '<leader>sr', b.resume, { desc = '[S]earch [R]esume' })
map('n', '<leader>s.', b.oldfiles, { desc = '[S]earch recent files' })
map('n', '<leader>sc', b.commands, { desc = '[S]earch [C]ommands' })
map('n', '<leader>st', '<cmd>TodoTelescope<CR>', { desc = '[S]earch [T]odos' })
map('n', '<leader><leader>', b.buffers, { desc = 'Find existing buffers' })

map('n', '<leader>/', function()
  b.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown({ winblend = 10, previewer = false }))
end, { desc = '[/] Fuzzy search in current buffer' })

map('n', '<leader>s/', function()
  b.live_grep({ grep_open_files = true, prompt_title = 'Live Grep in Open Files' })
end, { desc = '[S]earch [/] in open files' })

map('n', '<leader>sn', function() b.find_files({ cwd = vim.fn.stdpath('config') }) end, {
  desc = '[S]earch [N]eovim config',
})
