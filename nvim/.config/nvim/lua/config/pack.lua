-- Helpers around vim.pack (Neovim's built-in plugin manager).
--
-- Cheat sheet:
--   :PackUpdate          fetch updates, review in a buffer, :w to apply, :q to cancel
--   :PackUpdate {name}   same, for one or more plugins
--   :PackStatus          view installed plugins and revisions (no network)
--   :PackClean           delete plugins that are on disk but no longer in the config
--   :restart             reload Neovim after updating
--
-- The lockfile (nvim-pack-lock.json next to init.lua) pins exact revisions.
-- Commit it to git; on a new machine plugins install at those revisions.

--- Shorthand for GitHub sources: gh('owner/repo')
function _G.gh(repo) return 'https://github.com/' .. repo end

-- [[ Build hooks ]]
-- Run after a plugin is installed or updated. Defined before any
-- vim.pack.add() so they also run on first install.
local function run(name, cmd, cwd)
  local res = vim.system(cmd, { cwd = cwd }):wait()
  if res.code ~= 0 then
    local out = (res.stderr ~= '' and res.stderr) or res.stdout or ''
    vim.notify(('Build failed for %s:\n%s'):format(name, out), vim.log.levels.ERROR)
  end
end

local hooks = {
  ['telescope-fzf-native.nvim'] = function(ev)
    if vim.fn.executable('make') == 1 then run('telescope-fzf-native', { 'make' }, ev.data.path) end
  end,
  ['avante.nvim'] = function(ev)
    -- Build the Rust libraries from source; needs `cargo`. The prebuilt macOS
    -- release libraries link against a Nix store libiconv and fail to load.
    run('avante.nvim', { 'make' }, ev.data.path)
  end,
  ['nvim-treesitter'] = function(ev)
    if ev.data.kind ~= 'update' then return end -- parsers are installed by plugins/treesitter.lua
    if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
    vim.cmd('TSUpdate')
  end,
}

vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('user-pack-hooks', { clear = true }),
  callback = function(ev)
    local kind = ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then return end
    local hook = hooks[ev.data.spec.name]
    if hook then hook(ev) end
  end,
})

-- [[ Commands ]]
local cmd = vim.api.nvim_create_user_command

cmd('PackUpdate', function(opts)
  local names = #opts.fargs > 0 and opts.fargs or nil
  vim.pack.update(names)
end, {
  nargs = '*',
  desc = 'Update plugins (review, then :w to apply)',
  complete = function()
    return vim.tbl_map(function(p) return p.spec.name end, vim.pack.get(nil, { info = false }))
  end,
})

cmd('PackStatus', function() vim.pack.update(nil, { offline = true }) end, {
  desc = 'Show installed plugins (no network)',
})

cmd('PackClean', function()
  local stale = vim.iter(vim.pack.get(nil, { info = false }))
    :filter(function(p) return not p.active end)
    :map(function(p) return p.spec.name end)
    :totable()
  if #stale == 0 then return vim.notify('No unused plugins') end
  local ok = vim.fn.confirm('Delete unused plugins?\n' .. table.concat(stale, '\n'), '&Yes\n&No', 2)
  if ok == 1 then vim.pack.del(stale) end
end, { desc = 'Delete plugins no longer in the config' })
