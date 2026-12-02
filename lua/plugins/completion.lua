-- Completion with blink.cmp. Snippets use Neovim's built-in vim.snippet,
-- so no separate snippet engine is needed.
--
-- The menu does not pop up on its own: press <C-l> in insert mode to open or
-- close it. <leader>tc turns automatic popups on/off for the session.
--
-- Prefer zero completion plugins? Delete this file and its require() in
-- init.lua, then add to the LspAttach callback in plugins/lsp.lua:
--   vim.o.autocomplete = true
--   vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })

vim.pack.add({
  -- Pin to 1.x release tags so blink can download its prebuilt fuzzy matcher
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  gh("rafamadriz/friendly-snippets"),
})

vim.g.cmp_autoshow = false -- menu hidden until <C-l> by default

require("blink.cmp").setup({
  -- 'default': <C-y> accept, <C-n>/<C-p> select, <C-e> hide
  -- Other presets: 'super-tab', 'enter'
  keymap = {
    preset = "default",
    ["<C-l>"] = { "show", "hide" }, -- open/close the menu
    ["<C-space>"] = false,
  },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    menu = {
      auto_show = function()
        return vim.g.cmp_autoshow
      end,
    },
    documentation = { auto_show = false, auto_show_delay_ms = 300 },
  },
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
  -- Rust matcher if the prebuilt binary is available, Lua fallback otherwise
  fuzzy = { implementation = "prefer_rust" },
  signature = { enabled = true },
})

vim.keymap.set("n", "<leader>tc", function()
  vim.g.cmp_autoshow = not vim.g.cmp_autoshow
  vim.notify("Completion auto-popup: " .. (vim.g.cmp_autoshow and "on" or "off"))
end, { desc = "[T]oggle [C]ompletion popup" })

-- Give LSP servers blink's extended completion capabilities
vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
