-- ~/.config/nvim/init.lua
-- Requires Neovim 0.12+ (uses the built-in plugin manager, vim.pack).
--
-- Layout:
--   lua/config/   core editor settings (no plugins needed)
--   lua/plugins/  one file per area; each calls vim.pack.add() then sets up
--   lsp/          per-server LSP overrides (picked up by vim.lsp.config automatically)
--
-- Order matters: vim.pack.add() makes a plugin available immediately, so a
-- module can only require() plugins that were added before it (or in it).

if vim.fn.has("nvim-0.12") == 0 then
  vim.api.nvim_echo({ { "This config needs Neovim 0.12 or newer", "ErrorMsg" } }, true, {})
  return
end

-- Color
vim.o.termguicolors = true

-- Leader must be set before any plugin creates mappings.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Set to false if your terminal font isn't a Nerd Font.
vim.g.have_nerd_font = true

-- Core (plugin-free)
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.filetypes") -- .tpp/.asm detection, per-language indent
require("config.tabline") -- :TabRename + numbered tabline
require("config.statusline") -- one pill-shaped global statusline

-- Plugin manager helpers: build hooks and :Pack* commands.
-- Must come before the first vim.pack.add() so install hooks fire.
require("config.pack")

-- Plugins
require("plugins.ui") -- gruvbox, mini.nvim, which-key, gitsigns, autopairs, ...
require("plugins.treesitter")
require("plugins.telescope")
require("plugins.lsp")
require("plugins.completion")
require("plugins.format")
require("plugins.debug") -- nvim-dap
require("plugins.tools") -- neo-tree, lazygit, img-clip, typst-preview
require("plugins.ai") -- avante.nvim

-- vim: ts=2 sts=2 sw=2 et
