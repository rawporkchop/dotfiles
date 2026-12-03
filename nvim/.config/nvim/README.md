# Neovim config (vim.pack edition)

Oliver's Neovim config, rebuilt from kickstart.nvim for Neovim 0.12's built-in
plugin manager (`vim.pack`). It does not use lazy.nvim.

## Requirements

- Neovim **0.12+**
- `git`, `make`, a C compiler, `ripgrep`
- `tree-sitter` CLI (`brew install tree-sitter-cli`) to build parsers
- `lazygit` for `<leader>lg`, Sioyek for opening PDFs from neo-tree
- A Nerd Font (MonaspiceXe NF) or set `vim.g.have_nerd_font = false`

## Install

```sh
mv ~/.config/nvim ~/.config/nvim.kickstart
mv ~/.local/share/nvim ~/.local/share/nvim.kickstart   # old lazy.nvim plugins + Mason
mv ~/.local/state/nvim ~/.local/state/nvim.kickstart
cp -r nvim ~/.config/nvim
nvim            # installs plugins from nvim-pack-lock.json, then :restart
```

Mason installs lua_ls, clangd, ts_ls, eslint, tinymist, stylua, prettierd,
clang-format and the debug adapters (debugpy, js-debug-adapter, codelldb; delve once Go is installed)
in the background.

For `<C-h/j/k/l>` to cross into tmux panes, tmux needs the other half of
vim-tmux-navigator (`set -g @plugin 'christoomey/vim-tmux-navigator'` in
`~/.tmux.conf`, then `prefix + I`).

## Layout

```
init.lua                    entry point; requires everything in order
nvim-pack-lock.json         pinned plugin revisions — commit this
after/lsp/<server>.lua      per-server overrides (clangd, ts_ls, tinymist, lua_ls)
lua/config/options.lua      options (clipboard sync off, scrolloff 8, ui2)
lua/config/keymaps.lua      plugin-free keymaps (system clipboard <leader>y/Y/P)
lua/config/autocmds.lua     yank highlight, restore cursor, diagnostics
lua/config/filetypes.lua    .tpp → cpp, .asm → mips, C/C++ 4-space, web/typst 2-space
lua/config/tabline.lua      :TabRename + numbered tabline
lua/config/pack.lua         gh() helper, build hooks, :Pack* commands
lua/plugins/ui.lua          gruvbox, mini.nvim, which-key, gitsigns, autopairs, todo-comments, tmux-navigator
lua/plugins/treesitter.lua
lua/plugins/telescope.lua
lua/plugins/lsp.lua         servers + Mason tools list
lua/plugins/completion.lua  blink.cmp
lua/plugins/format.lua      conform (format on save; C/C++ only with .clang-format; <leader>tf toggles)
lua/plugins/debug.lua       nvim-dap + UI + adapters
lua/plugins/tools.lua       neo-tree (left sidebar), lazygit, img-clip, typst-preview
```

## Key bindings worth remembering

| Keys | Action |
|---|---|
| `<leader>e` / `\` | neo-tree toggle / reveal (in tree: `<leader>p` opens PDF in Sioyek) |
| `<leader>lg` | lazygit |
| `<leader>pi` | paste image |
| `<leader>f` / `<leader>tf` | format / toggle format on save |
| `<leader>d…` | debug (db breakpoint, dc continue, du UI, df… Telescope) |
| ← ↑ → ↓ | **during a debug session only**: run to cursor / out / over / into |
| F5 F10 F11 F12 S-F5 | continue / over / into / out / stop |
| `<leader>h…`, `]c` `[c` | git hunks (`<leader>hi` preview inline) |
| `<leader>y` / `<leader>Y` / `<leader>P` | yank / yank line / paste with the system clipboard |
| `<C-h/j/k/l>` | move between splits and tmux panes |
| `<leader>R` | `:restart` |
| `:TabRename name` | name the current tab |

## Managing plugins

| Task | How |
|---|---|
| Add | `vim.pack.add({ gh('owner/repo') })` in the right file, then `:restart` |
| Pin | `{ src = gh('owner/repo'), version = vim.version.range('1.*') }` |
| Update | `:PackUpdate` → review → `:w` → `:restart` |
| Status | `:PackStatus` |
| Remove | delete the line, `:restart`, `:PackClean` |
| Roll back | `git checkout nvim-pack-lock.json`, `:restart`, `:lua vim.pack.update(nil, { target = 'lockfile' })` |

## Adding a language

1. Add the server to `servers` (and its formatter to `tools`) in `lua/plugins/lsp.lua`.
2. Optional: create `after/lsp/<server>.lua` for settings. It must be under `after/`,
   or nvim-lspconfig's defaults override it.
3. Optional: add a formatter to `formatters_by_ft` in `lua/plugins/format.lua`.

## Decisions carried over from the old config (Nov 2026 review)

Kept: named tabs, .tpp/.asm filetypes, scrolloff 8, per-language indent, clipboard
sync off, gruvbox, clangd/ts_ls/eslint/tinymist, prettierd + clang-format, format
on save for all filetypes (C/C++ only in projects with a `.clang-format`), nvim-dap (arrow keys stepping only
during a session), lazygit, neo-tree (now a left sidebar) with the Sioyek PDF mapping, img-clip,
typst-preview, gitsigns hunk keymaps.

Newly working: autopairs. It was in the old config but never loaded.

Fixed: gruvbox italic option name; clangd's `.tpp` hook (unneeded, since `.tpp`
is detected as C++); the `swift.lua` treesitter override that removed parsers and
turned off auto-install; the `<leader>t` Python toggle that blocked the toggle menu.

Dropped: Neovide font, Python tmux runner, C/C++ build/run keys, Swift/sourcekit,
xcodebuild, nvim-jdtls, obsidian, peek, nvim-coverage, dadbod, vim-mips (MIPS files
use the generic `asm` treesitter parser instead), neo-tree's `<leader>tc` Typst compile.

Servers start only when listed in `lsp.lua`. Mason's auto-enable is off on purpose.
