-- AI assistant (avante.nvim). Rust libraries are downloaded by the hook in config/pack.lua.
-- Default keymaps: <leader>aa ask, <leader>ae edit selection, <leader>at toggle sidebar.

vim.pack.add({
  -- nui.nvim and img-clip.nvim are added in plugins/tools.lua
  gh("ColinKennedy/mega.logging"),
  gh("ColinKennedy/mega.cmdparse"),
  { src = gh("avante-corp/avante.nvim"), version = vim.version.range("0.*") },
})

require("avante").setup({
  -- Claude Code over ACP, so it uses the claude.ai (Pro) login instead of an API key.
  -- Needs `npm i -g @agentclientprotocol/claude-agent-acp` under fnm's default Node;
  -- the alias path keeps it reachable in projects that pin another Node version.
  provider = "claude-code",
  selection = { hint_display = "none" }, -- no keymap popover on visual selection
  acp_providers = {
    ["claude-code"] = {
      command = vim.fn.expand("~/.local/share/fnm/aliases/default/bin/claude-agent-acp"),
      env = { ACP_PERMISSION_MODE = "default" }, -- ask before edits/commands (avante defaults to bypassPermissions)
    },
  },
})
