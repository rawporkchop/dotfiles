-- One pill-shaped statusline across the bottom, shared by all splits:
--    NORMAL  main  lua/config/statusline.lua +      lua  42%  12:5 
-- Each field shows only when it applies; non-file buffers (neo-tree,
-- terminal, dashboard) get just the mode and branch.

vim.o.laststatus = 3 -- one global statusline

-- Gruvbox colors, matching the tmux tabs and tabline
local body = { fg = '#a89984', bg = '#3c3836' }
local modes = {
  n = { 'NORMAL', '#fabd2f' },
  i = { 'INSERT', '#83a598' },
  v = { 'VISUAL', '#fe8019' },
  V = { 'V-LINE', '#fe8019' },
  ['\22'] = { 'V-BLOCK', '#fe8019' },
  s = { 'SELECT', '#fe8019' },
  S = { 'S-LINE', '#fe8019' },
  ['\19'] = { 'S-BLOCK', '#fe8019' },
  R = { 'REPLACE', '#fb4934' },
  c = { 'COMMAND', '#b8bb26' },
  t = { 'TERMINAL', '#8ec07c' },
}

-- Reapplied on :colorscheme, which would otherwise reset them
local function set_hl()
  local hl = vim.api.nvim_set_hl
  hl(0, 'StatusLine', { fg = body.fg, bg = 'NONE' })
  hl(0, 'StatusLineNC', { fg = body.fg, bg = 'NONE' })
  hl(0, 'StlBody', body)
  hl(0, 'StlFile', { fg = '#ebdbb2', bg = body.bg })
  hl(0, 'StlEdge', { fg = body.bg, bg = 'NONE' })
  for key, m in pairs(modes) do
    local name = 'StlMode' .. key:byte()
    hl(0, name, { fg = '#282828', bg = m[2], bold = true })
    hl(0, name .. 'Edge', { fg = m[2], bg = 'NONE' })
    hl(0, name .. 'Sep', { fg = m[2], bg = body.bg })
  end
end
set_hl()

local group = vim.api.nvim_create_augroup('user-statusline', { clear = true })
vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_hl })
vim.api.nvim_create_autocmd('ModeChanged', {
  group = group,
  callback = function() vim.cmd.redrawstatus() end,
})

local function esc(s) return (s:gsub('%%', '%%%%')) end

function _G.MyStatusline()
  local mode = vim.api.nvim_get_mode().mode
  local key = mode:sub(1, 1)
  if key == 'n' or key == 'o' then key = 'n' end
  if not modes[key] then key = 'n' end
  local m = 'StlMode' .. key:byte()

  local s = '%#' .. m .. 'Edge#%#' .. m .. '# ' .. modes[key][1] .. ' %#' .. m .. 'Sep#%#StlBody#'

  local branch = vim.b.gitsigns_head
  if branch and branch ~= '' then s = s .. '  ' .. esc(branch) end

  local is_file = vim.bo.buftype == '' or vim.bo.buftype == 'help'
  if is_file then
    local name = vim.fn.expand('%:~:.')
    if name == '' then name = '[No Name]' end
    s = s .. '  %#StlFile#' .. esc(name) .. '%#StlBody#'
    if vim.bo.modified then s = s .. ' +' end
  end

  s = s .. '%='
  if is_file then
    if vim.bo.filetype ~= '' then s = s .. esc(vim.bo.filetype) .. '  ' end
    s = s .. '%p%%  %l:%v '
  end
  return s .. '%#StlEdge#'
end

vim.o.statusline = '%!v:lua.MyStatusline()'
