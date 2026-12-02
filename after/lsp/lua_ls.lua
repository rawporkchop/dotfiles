-- Overrides merged on top of nvim-lspconfig's lua_ls defaults.
-- Any file lsp/<server>.lua works the same way.
return {
  settings = {
    Lua = {
      completion = { callSnippet = 'Replace' },
      diagnostics = { globals = { 'vim' } },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME }, -- Neovim API completion
      },
      telemetry = { enable = false },
    },
  },
}
