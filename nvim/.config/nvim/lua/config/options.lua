-- Core options. See `:help option-list`.
local o = vim.o

o.number = true
o.relativenumber = true
o.mouse = 'a'
o.showmode = false -- statusline already shows the mode

-- System clipboard sync is OFF: use "+y / "+p for the OS clipboard.
-- To turn it on, uncomment:
-- vim.schedule(function() o.clipboard = 'unnamedplus' end)

o.breakindent = true
o.undofile = true
o.ignorecase = true
o.smartcase = true
o.signcolumn = 'yes'
o.updatetime = 250
o.autoread = true -- reload files changed outside nvim (see autocmds.lua)
o.timeoutlen = 300
o.splitright = true
o.splitbelow = true

o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

o.inccommand = 'split' -- live preview of :substitute
o.cursorline = true
o.scrolloff = 12 -- also kept at the end of the file (see autocmds.lua)
o.confirm = true -- ask instead of failing on :q with unsaved changes

-- Indentation defaults (guess-indent adjusts per file)
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2

-- Folds: start fully open; treesitter sets foldexpr per buffer.
o.foldlevelstart = 99

-- Popup menu (new 0.12 options)
o.pumborder = 'rounded'
o.winborder = 'rounded' -- floating windows (hover, diagnostics, etc.)

-- Experimental 0.12 message UI: no more "Press ENTER" prompts.
-- Comment out if anything looks off.
pcall(function() require('vim._core.ui2').enable({}) end)
