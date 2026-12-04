-- Look & feel and small quality-of-life plugins.

vim.pack.add({
  gh("ellisonleao/gruvbox.nvim"),
  gh("windwp/nvim-autopairs"),
  gh("nvim-mini/mini.nvim"),
  gh("nvim-lualine/lualine.nvim"),
  gh("folke/which-key.nvim"),
  gh("lewis6991/gitsigns.nvim"),
  gh("NMAC427/guess-indent.nvim"),
  gh("nvim-lua/plenary.nvim"), -- needed by todo-comments and telescope
  gh("folke/todo-comments.nvim"),
  gh("christoomey/vim-tmux-navigator"), -- <C-h/j/k/l> across splits and tmux panes
})

-- [[ Colorscheme ]]
require("gruvbox").setup({ italic = { comments = false } })
vim.cmd.colorscheme("gruvbox")

-- [[ mini.nvim ]] — a collection of small, independent modules
-- Icons (also stands in for nvim-web-devicons for other plugins, lualine included)
if vim.g.have_nerd_font then
  require("mini.icons").setup({
    -- Resolve .conf files by name/path (kitty.conf -> kitty) instead of the
    -- cached extension icon, which depends on the cwd it was first looked up in.
    use_file_extension = function(ext) return ext ~= "conf" end,
  })
  MiniIcons.mock_nvim_web_devicons()
end

-- Better text objects: va), yinq, ci'
require("mini.ai").setup({ n_lines = 500 })

-- Surround: saiw) add, sd' delete, sr)' replace
require("mini.surround").setup()

-- [[ Statusline ]] — lualine with powerline arrows to match the tmux bar
-- (egel/tmux-gruvbox). Falls back to plain bars without a Nerd Font.
local nf = vim.g.have_nerd_font
require("lualine").setup({
  options = {
    theme = "gruvbox",
    icons_enabled = nf,
    section_separators = nf and { left = "", right = "" } or { left = "", right = "" },
    component_separators = nf and { left = "", right = "" } or { left = "|", right = "|" },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { { "filename", path = 3 } }, -- ~/Notes/.../file.typ
    lualine_x = { "filetype", "encoding", { "fileformat", icons_enabled = false }, "filesize" },
    lualine_y = { "progress" },
    lualine_z = { "location" }, -- 948:64
  },
})

-- [[ which-key ]] — shows pending keybinds
require("which-key").setup({
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  spec = {
    { "<leader>s", group = "[S]earch", mode = { "n", "v" } },
    { "<leader>t", group = "[T]oggle" },
    { "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
    { "gr", group = "LSP actions", mode = { "n" } },
    { "<leader>d", group = "[D]ebug", mode = { "n", "v" } },
    { "<leader>df", group = "[D]ebug [F]ind" },
    { "<leader>p", group = "[P]aste" },
    { "<leader>l", group = "[L]azygit" },
  },
})

-- [[ gitsigns ]]
require("gitsigns").setup({
  signs = {
    add = { text = "+" },
    change = { text = "~" },
    delete = { text = "_" },
    topdelete = { text = "‾" },
    changedelete = { text = "~" },
  },
  on_attach = function(bufnr)
    local gs = require("gitsigns")
    local function map(mode, l, r, desc)
      vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
    end

    map("n", "]c", function()
      if vim.wo.diff then
        return vim.cmd.normal({ "]c", bang = true })
      end
      gs.nav_hunk("next")
    end, "Next git [c]hange")
    map("n", "[c", function()
      if vim.wo.diff then
        return vim.cmd.normal({ "[c", bang = true })
      end
      gs.nav_hunk("prev")
    end, "Previous git [c]hange")

    map("v", "<leader>hs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage hunk")
    map("v", "<leader>hr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset hunk")
    map("n", "<leader>hs", gs.stage_hunk, "[S]tage hunk")
    map("n", "<leader>hr", gs.reset_hunk, "[R]eset hunk")
    map("n", "<leader>hS", gs.stage_buffer, "[S]tage buffer")
    map("n", "<leader>hR", gs.reset_buffer, "[R]eset buffer")
    map("n", "<leader>hp", gs.preview_hunk, "[P]review hunk")
    map("n", "<leader>hi", gs.preview_hunk_inline, "Preview hunk [i]nline")
    map("n", "<leader>hb", gs.blame_line, "[B]lame line")
    map("n", "<leader>hd", gs.diffthis, "[D]iff against index")
    map("n", "<leader>hD", function()
      gs.diffthis("@")
    end, "[D]iff against last commit")
    map("n", "<leader>tb", gs.toggle_current_line_blame, "[T]oggle git [b]lame line")  end,
})

-- [[ Misc ]]
-- Detect indentation per file, except for filetypes with a fixed rule in
-- config/filetypes.lua (those always use the rule).
require("guess-indent").setup({
  filetype_exclude = vim.list_extend({ "netrw", "tutor" }, vim.tbl_keys(require("config.filetypes").indent)),
})
require("todo-comments").setup({ signs = false })

-- Auto-close brackets and quotes. check_ts uses treesitter to avoid pairing
-- inside strings/comments. (Your old config had this file but never loaded it.)
require("nvim-autopairs").setup({ check_ts = true })
