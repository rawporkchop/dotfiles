-- Numbered tabline with optional custom tab names.
--   :TabRename <name>   name the current tab
--   :TabRename          go back to showing the buffer name

vim.api.nvim_create_user_command('TabRename', function(opts)
  vim.t.tabname = opts.args ~= '' and opts.args or nil
  vim.cmd.redrawtabline()
end, { nargs = '?', desc = 'Name the current tab' })

function _G.MyTabline()
  local s = ''
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local hl = (i == vim.fn.tabpagenr()) and '%#TabLineSel#' or '%#TabLine#'
    local buf = vim.fn.tabpagebuflist(i)[vim.fn.tabpagewinnr(i)]
    local ok, name = pcall(vim.api.nvim_tabpage_get_var, tab, 'tabname')
    if not ok then
      name = vim.fn.fnamemodify(vim.fn.bufname(buf), ':t')
      if name == '' then name = '[No Name]' end
    end
    local mod = vim.bo[buf].modified and ' +' or ''
    s = s .. hl .. '%' .. i .. 'T ' .. i .. ': ' .. name .. mod .. ' '
  end
  return s .. '%#TabLineFill#%T'
end

vim.o.tabline = '%!v:lua.MyTabline()'
vim.o.showtabline = 2 -- always show (1 = only with 2+ tabs)
