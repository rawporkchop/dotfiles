-- File explorer (neo-tree), lazygit, image paste, Typst preview.

vim.pack.add({
  gh("MunifTanjim/nui.nvim"),
  { src = gh("nvim-neo-tree/neo-tree.nvim"), version = "v3.x" },
  gh("kdheepak/lazygit.nvim"),
  gh("HakonHarnes/img-clip.nvim"),
  gh("al-kot/typst-preview.nvim"),
})

-- [[ neo-tree ]] left sidebar explorer
-- <leader>e toggle, \ reveal current file (\ again closes)
-- Inside the tree: <leader>p opens the selected PDF in Sioyek
local function open_pdf(path)
  vim.fn.jobstart({ "open", "-a", "Sioyek", path }, { detach = true })
end

require("neo-tree").setup({
  close_if_last_window = true,
  filesystem = {
    follow_current_file = { enabled = true },
    hijack_netrw_behavior = "open_default",
    use_libuv_file_watcher = true,
    window = {
      position = "left",
      width = 32,
      -- popup = { size = { width = "45%", height = "70%" }, position = "50%" },
      mappings = {
        ["\\"] = "close_window",
        ["<space>"] = false, -- keep <space> free for the leader key
        ["<leader>p"] = function(state)
          local path = state.tree:get_node():get_id()
          if path:match("%.pdf$") then
            open_pdf(path)
          end
        end,
      },
    },
  },
  git_status = { async = true },
})

vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle<CR>", { desc = "Toggle file [E]xplorer" })
vim.keymap.set("n", "\\", "<cmd>Neotree reveal<CR>", { desc = "NeoTree reveal", silent = true })

-- [[ lazygit ]] needs the `lazygit` binary installed
vim.keymap.set("n", "<leader>lg", "<cmd>LazyGit<CR>", { desc = "[L]azy[G]it" })

-- [[ img-clip ]]
require("img-clip").setup({})
vim.keymap.set("n", "<leader>pi", "<cmd>PasteImage<CR>", { desc = "[P]aste [I]mage from clipboard" })

-- [[ typst-preview ]] renders the PDF inside Neovim via the kitty graphics
-- protocol, so it needs kitty or wezterm (not alacritty), plus `typst` and
-- `pdfinfo`. Commands: :TypstPreviewStart / :TypstPreviewStop / :TypstPreviewGoTo n / :TypstPreviewLogs
-- Keymaps (typst buffers only): <leader>T + s start, q stop, n/p next/prev
-- page, g/G first/last page, r refresh
local typst_preview = require("typst-preview")
typst_preview.setup({})

-- Fix: the plugin assumes the code and preview windows span the whole screen,
-- so a sidebar (neo-tree) to their left shifts the image that many columns
-- left. It right-aligns the image at meta.win_cols, so set win_cols to the
-- preview window's actual right edge. `state` is local to the plugin's
-- preview module, hence the upvalue lookup.
do
  local preview = require("typst-preview.preview")
  local update_meta = preview.update_meta
  local state
  for i = 1, math.huge do
    local name, value = debug.getupvalue(update_meta, i)
    if not name then break end
    if name == "state" then state = value end
  end
  if state then
    preview.update_meta = function()
      update_meta()
      local win = state.preview.win
      if win and vim.api.nvim_win_is_valid(win) then
        state.meta.win_cols = vim.fn.win_screenpos(win)[2] + vim.api.nvim_win_get_width(win) - 1
      end
    end

    -- The plugin only refits on VimResized, so toggling neo-tree leaves the
    -- preview pane wider than the page. Refit when the preview window resizes.
    vim.api.nvim_create_autocmd("WinResized", {
      group = vim.api.nvim_create_augroup("user-typst-preview-resize", { clear = true }),
      callback = function()
        local win = state.preview.win
        if not (win and state.code.compiled and vim.tbl_contains(vim.v.event.windows, win)) then return end
        preview.update_meta()
        preview.update_preview_size(true)
        preview.render()
      end,
    })
  else
    vim.notify("typst-preview: internals changed, neo-tree offset fix not applied", vim.log.levels.WARN)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user-typst-preview", { clear = true }),
  pattern = "typst",
  callback = function(ev)
    local function map(lhs, fn, desc)
      vim.keymap.set("n", "<leader>T" .. lhs, fn, { buffer = ev.buf, desc = desc })
    end
    map("s", typst_preview.start, "[T]ypst preview [s]tart")
    map("q", typst_preview.stop, "[T]ypst preview [q]uit")
    map("n", function() typst_preview.next_page() end, "[T]ypst [n]ext page")
    map("p", function() typst_preview.prev_page() end, "[T]ypst [p]revious page")
    map("g", typst_preview.first_page, "[T]ypst first page")
    map("G", typst_preview.last_page, "[T]ypst last page")
    map("r", typst_preview.refresh, "[T]ypst preview [r]efresh")
  end,
})
