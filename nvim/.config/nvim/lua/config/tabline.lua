-- Numbered, pill-shaped tabline matching the tmux tabs, with optional
-- custom tab names. Hidden while there is only one tab.
--   :TabRename <name>   name the current tab
--   :TabRename          go back to showing the buffer name

vim.api.nvim_create_user_command('TabRename', function(opts)
  vim.t.tabname = opts.args ~= '' and opts.args or nil
  vim.cmd.redrawtabline()
end, { nargs = '?', desc = 'Name the current tab' })

-- Gruvbox colors from the tmux theme (tmux/.tmux.conf). Reapplied on
-- :colorscheme, which would otherwise reset them.
local function set_hl()
  local hl = vim.api.nvim_set_hl
  hl(0, 'TabLineFill', { bg = 'NONE' })
  hl(0, 'TabLine', { fg = '#a89984', bg = '#3c3836' })
  hl(0, 'TabLineEdge', { fg = '#3c3836', bg = 'NONE' })
  hl(0, 'TabLineSel', { fg = '#282828', bg = '#fabd2f', bold = true })
  hl(0, 'TabLineSelEdge', { fg = '#fabd2f', bg = 'NONE' })
end
set_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('user-tabline', { clear = true }),
  callback = set_hl,
})

function _G.MyTabline()
  local s = ''
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local sel = i == vim.fn.tabpagenr()
    local hl = sel and '%#TabLineSel#' or '%#TabLine#'
    local edge = sel and '%#TabLineSelEdge#' or '%#TabLineEdge#'
    local buf = vim.fn.tabpagebuflist(i)[vim.fn.tabpagewinnr(i)]
    local ok, name = pcall(vim.api.nvim_tabpage_get_var, tab, 'tabname')
    if not ok then
      name = vim.fn.fnamemodify(vim.fn.bufname(buf), ':t')
      if name == '' then name = '[No Name]' end
    end
    local mod = vim.bo[buf].modified and ' +' or ''
    s = s .. '%' .. i .. 'T' .. edge .. '' .. hl .. i .. ' ' .. name .. mod .. edge .. ''
    s = s .. '%#TabLineFill# '
  end
  return s .. '%#TabLineFill#%T'
end

vim.o.tabline = '%!v:lua.MyTabline()'
vim.o.showtabline = 1 -- only with 2+ tabs (2 = always)
