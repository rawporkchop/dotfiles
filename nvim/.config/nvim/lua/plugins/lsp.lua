-- LSP using Neovim's built-in client (vim.lsp.config / vim.lsp.enable).
--
-- nvim-lspconfig now only ships default server configs (cmd, filetypes,
-- root markers). Mason installs the server binaries.
--
-- Built-in LSP keymaps you get for free (`:help lsp-defaults`):
--   K    hover            grn  rename          gra  code action
--   grr  references       gri  implementation  grt  type definition
--   gO   document symbols <C-s> (insert) signature help
-- Below, some of these are swapped for Telescope pickers.
--
-- To add a server: put its name in `servers`. For custom settings, create
-- after/lsp/<name>.lua returning a table (see after/lsp/lua_ls.lua) — it's merged in
-- automatically.

vim.pack.add({
  gh('neovim/nvim-lspconfig'),
  gh('mason-org/mason.nvim'),
  gh('mason-org/mason-lspconfig.nvim'),
  gh('WhoIsSethDaniel/mason-tool-installer.nvim'),
  gh('j-hui/fidget.nvim'), -- LSP progress messages
})

-- Language servers (nvim-lspconfig names). Uncomment / add what you use.
-- Overrides for each live in after/lsp/<name>.lua.
local servers = {
  'lua_ls',
  'clangd', -- C/C++ (after/lsp/clangd.lua adds clang-tidy)
  'ts_ls', -- TypeScript/JavaScript (after/lsp/ts_ls.lua adds inlay hints)
  'eslint',
  'tinymist', -- Typst (after/lsp/tinymist.lua: typstyle, PDF on save)
  -- 'pyright',
  -- 'gopls',
  -- 'rust_analyzer',
}

-- Extra Mason tools (formatters, linters, debug adapters) — names as shown in :Mason
local tools = {
  'stylua',
  'prettierd',
  'clang-format',
  -- Debug adapters for plugins/debug.lua
  'debugpy',
  'js-debug-adapter',
  -- 'delve', -- needs `go` installed; enable alongside gopls
  'codelldb',
}

require('fidget').setup({})
require('mason').setup({})
require('mason-lspconfig').setup({ automatic_enable = false })
require('mason-tool-installer').setup({ ensure_installed = vim.list_extend(vim.deepcopy(servers), tools) })

vim.lsp.enable(servers)

-- [[ Per-buffer setup when a server attaches ]]
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('user-lsp-attach', { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local function map(keys, fn, desc, mode)
      vim.keymap.set(mode or 'n', keys, fn, { buffer = buf, desc = 'LSP: ' .. desc })
    end

    local b = require('telescope.builtin')
    map('grr', b.lsp_references, '[G]oto [R]eferences')
    map('gri', b.lsp_implementations, '[G]oto [I]mplementation')
    map('grd', b.lsp_definitions, '[G]oto [D]efinition')
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
    map('grt', b.lsp_type_definitions, '[G]oto [T]ype definition')
    map('gO', b.lsp_document_symbols, 'Document symbols')
    map('gW', b.lsp_dynamic_workspace_symbols, 'Workspace symbols')

    -- Highlight references of the word under the cursor
    if client:supports_method('textDocument/documentHighlight', buf) then
      local hl = vim.api.nvim_create_augroup('user-lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = buf, group = hl, callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = buf, group = hl, callback = vim.lsp.buf.clear_references,
      })
      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('user-lsp-detach', { clear = true }),
        callback = function(ev2)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds({ group = 'user-lsp-highlight', buffer = ev2.buf })
        end,
      })
    end

    if client:supports_method('textDocument/inlayHint', buf) then
      map('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }))
      end, '[T]oggle inlay [H]ints')
    end
  end,
})
