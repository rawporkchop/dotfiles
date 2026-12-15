local group = vim.api.nvim_create_augroup('user-config', { clear = true })

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd('TextYankPost', {
  group = group,
  callback = function() vim.hl.on_yank() end,
})

-- Return to last cursor position when reopening a file
vim.api.nvim_create_autocmd('BufReadPost', {
  group = group,
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local lines = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= lines and vim.bo[ev.buf].filetype ~= 'gitcommit' then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Autoreload files changed on disk. 'autoread' only acts when nvim checks,
-- so check on focus/idle, and watch each file buffer so changes land even
-- while nvim sits unfocused in another pane.
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'TermLeave' }, {
  group = group,
  callback = function()
    if vim.fn.getcmdwintype() == '' then vim.cmd('checktime') end
  end,
})

local watchers = {}

local function unwatch(buf)
  if watchers[buf] then
    watchers[buf]:stop()
    watchers[buf] = nil
  end
end

local function watch(buf)
  unwatch(buf)
  if vim.bo[buf].buftype ~= '' then return end
  local path = vim.api.nvim_buf_get_name(buf)
  if path == '' or not vim.uv.fs_stat(path) then return end
  local w = vim.uv.new_fs_event()
  if not w then return end
  watchers[buf] = w
  w:start(path, {}, vim.schedule_wrap(function(err, _, events)
    if err or not vim.api.nvim_buf_is_valid(buf) then return unwatch(buf) end
    pcall(vim.cmd, 'checktime ' .. buf)
    -- Atomic saves (write tmp + rename) replace the inode; re-arm the watcher
    if events.rename then watch(buf) end
  end))
end

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'BufFilePost' }, {
  group = group,
  callback = function(ev) watch(ev.buf) end,
})

vim.api.nvim_create_autocmd({ 'BufDelete', 'BufWipeout' }, {
  group = group,
  callback = function(ev) unwatch(ev.buf) end,
})

vim.api.nvim_create_autocmd('FileChangedShellPost', {
  group = group,
  callback = function(ev)
    vim.notify('Reloaded ' .. vim.fn.fnamemodify(ev.file, ':~:.'), vim.log.levels.INFO)
  end,
})

-- 'scrolloff' stops working at the end of a file because nvim won't scroll
-- past the last line. Scroll past it ourselves so the cursor keeps the same
-- margin from the bottom of the window.
local function eof_scrolloff()
  if vim.api.nvim_win_get_config(0).relative ~= '' then return end
  local height = vim.api.nvim_win_get_height(0)
  local so = math.min(vim.o.scrolloff, math.floor((height - 1) / 2))
  local below = height - vim.fn.winline()
  if below >= so then return end
  local view = vim.fn.winsaveview()
  local topline = math.min(view.topline + so - below, view.lnum)
  if topline ~= view.topline then
    view.topline = topline
    vim.fn.winrestview(view)
  end
end

vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'WinResized' }, {
  group = group,
  callback = eof_scrolloff,
})

-- Diagnostics look & feel
vim.diagnostic.config({
  severity_sort = true,
  float = { source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  virtual_text = { source = 'if_many', spacing = 2 },
  jump = { -- show the float when jumping with [d / ]d
    on_jump = function(diagnostic, bufnr)
      if diagnostic then vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false }) end
    end,
  },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚 ',
      [vim.diagnostic.severity.WARN] = '󰀪 ',
      [vim.diagnostic.severity.INFO] = '󰋽 ',
      [vim.diagnostic.severity.HINT] = '󰌶 ',
    },
  } or {},
})
