-- File explorer (neo-tree), lazygit, image paste, Typst preview.

vim.pack.add({
  gh("MunifTanjim/nui.nvim"),
  { src = gh("nvim-neo-tree/neo-tree.nvim"), version = "v3.x" },
  gh("kdheepak/lazygit.nvim"),
  gh("HakonHarnes/img-clip.nvim"),
  { src = gh("chomosuke/typst-preview.nvim"), version = vim.version.range("1.*") },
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

-- [[ typst-preview ]] :TypstPreview / :TypstPreviewStop
require("typst-preview").setup({})
