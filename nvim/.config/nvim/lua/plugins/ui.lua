-- Look & feel and small quality-of-life plugins.

vim.pack.add({
  gh("ellisonleao/gruvbox.nvim"),
  gh("windwp/nvim-autopairs"),
  gh("nvim-mini/mini.nvim"),
  gh("folke/which-key.nvim"),
  gh("lewis6991/gitsigns.nvim"),
  gh("NMAC427/guess-indent.nvim"),
  gh("nvim-lua/plenary.nvim"), -- needed by todo-comments and telescope
  gh("folke/todo-comments.nvim"),
  gh("christoomey/vim-tmux-navigator"), -- <C-h/j/k/l> across splits and tmux panes
  gh("nvimdev/dashboard-nvim"),
})

-- [[ Colorscheme ]]
local p = require("gruvbox").palette
require("gruvbox").setup({
  italic = { comments = false },
  overrides = {
    DashboardHeader = { link = "GruvboxYellow" },
    DashboardIcon = { link = "GruvboxFg1" },
    DashboardDesc = { link = "GruvboxFg1" },
    DashboardShortCut = { link = "GruvboxGray" },
    DashboardKey = { link = "GruvboxOrange" },
    DashboardFooter = { link = "GruvboxGray" },

    -- avante.nvim ships One Dark colors; it skips any group already defined here.
    -- Reversed* groups sit on NormalFloat, whose background is dark1.
    AvanteTitle = { fg = p.dark0, bg = p.bright_green },
    AvanteReversedTitle = { fg = p.bright_green, bg = p.dark1 },
    AvanteSubtitle = { fg = p.dark0, bg = p.bright_aqua },
    AvanteReversedSubtitle = { fg = p.bright_aqua, bg = p.dark1 },
    AvanteThirdTitle = { fg = p.light1, bg = p.dark2 },
    AvanteReversedThirdTitle = { fg = p.dark2, bg = p.dark1 },
    AvanteConfirmTitle = { fg = p.dark0, bg = p.bright_red },
    AvanteButtonDefault = { fg = p.dark0, bg = p.light4 },
    AvanteButtonDefaultHover = { fg = p.dark0, bg = p.bright_green },
    AvanteButtonPrimary = { fg = p.dark0, bg = p.light4 },
    AvanteButtonPrimaryHover = { fg = p.dark0, bg = p.bright_aqua },
    AvanteButtonDanger = { fg = p.dark0, bg = p.light4 },
    AvanteButtonDangerHover = { fg = p.dark0, bg = p.bright_red },
    AvanteStateSpinnerGenerating = { fg = p.dark0, bg = p.bright_purple },
    AvanteStateSpinnerToolCalling = { fg = p.dark0, bg = p.bright_aqua },
    AvanteStateSpinnerFailed = { fg = p.dark0, bg = p.bright_red },
    AvanteStateSpinnerSucceeded = { fg = p.dark0, bg = p.bright_green },
    AvanteStateSpinnerSearching = { fg = p.dark0, bg = p.bright_blue },
    AvanteStateSpinnerThinking = { fg = p.dark0, bg = p.bright_yellow },
    AvanteStateSpinnerCompacting = { fg = p.dark0, bg = p.bright_orange },
    AvanteTaskRunning = { link = "GruvboxPurple" },
    AvanteTaskCompleted = { link = "GruvboxGreen" },
    AvanteTaskFailed = { link = "GruvboxRed" },
    AvanteThinking = { link = "GruvboxYellow" },
    AvanteToBeDeleted = { bg = p.dark_red, strikethrough = true },
    AvanteToBeDeletedWOStrikethrough = { link = "DiffDelete" },
    AvanteConflictCurrent = { bg = p.dark_red, bold = true },
    AvanteConflictIncoming = { bg = p.dark_green, bold = true },
  },
})
vim.cmd.colorscheme("gruvbox")

-- [[ mini.nvim ]] — a collection of small, independent modules
-- Icons (also stands in for nvim-web-devicons for other plugins)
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

local nf = vim.g.have_nerd_font

-- [[ Dashboard ]] start screen when nvim is opened without arguments.
-- Press the key on the right (the last key of the shown mapping) or <CR>
-- on a line. The "󱁐 s" part is the same action's global <leader> mapping.
local function item(icon, desc, key, action, leader)
  return {
    icon = nf and icon .. "  " or "",
    desc = desc,
    key = key,
    key_format = "", -- hints are drawn below instead
    action = action,
    hint = { leader and ((nf and "󱁐 " or "SPC ") .. leader .. " ") or "", key },
  }
end

-- The dashboard centers each header line on its own, so pad them to one width.
local logo = vim.split([[
                               __
  ___     ___    ___   __  __ /\_\    ___ ___
 / _ `\  / __`\ / __`\/\ \/\ \\/\ \  / __` __`\
/\ \/\ \/\  __//\ \_\ \ \ \_/ |\ \ \/\ \/\ \/\ \
\ \_\ \_\ \____\ \____/\ \___/  \ \_\ \_\ \_\ \_\
 \/_/\/_/\/____/\/___/  \/__/    \/_/\/_/\/_/\/_/]], "\n")
local width = math.max(unpack(vim.tbl_map(vim.fn.strwidth, logo)))
local header = vim.tbl_map(function(l) return l .. (" "):rep(width - vim.fn.strwidth(l)) end, logo)
vim.list_extend(header, { "", "" })

local center = {
  item("󰈔", "New file", "e", "enew | startinsert"),
  item("󰍉", "Find file", "f", "Telescope find_files", "s"),
  item("󰋚", "Recently opened files", ".", "Telescope oldfiles", "s"),
  item("󰊄", "Find word", "g", "Telescope live_grep", "s"),
  item("󰒓", "Neovim config", "n", function()
    require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
  end, "s"),
  item("󰊢", "Lazygit", "l", "LazyGit"),
  item("󰚰", "Update plugins", "u", "PackUpdate"),
  item("󰗼", "Quit", "q", "qa"),
}

require("dashboard").setup({
  theme = "doom",
  hide = { statusline = false }, -- keep the statusline visible
  config = {
    vertical_center = true,
    header = header,
    center = center,
    footer = function()
      return { "", "neovim loaded " .. #vim.pack.get(nil, { info = false }) .. " plugins" }
    end,
  },
})

-- dashboard-nvim centers on the whole screen ('columns'), which pushes it
-- right when a sidebar like neo-tree is open. Center on its own window
-- instead, and redraw whenever that window changes size.
local function dashboard_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "dashboard" then return win end
  end
end

-- Draw the key hints ourselves: the plugin pads them by byte count, which
-- misaligns anything with a Nerd Font glyph in it.
local hint_ns = vim.api.nvim_create_namespace("user-dashboard-hints")
local hint_width = math.max(unpack(vim.tbl_map(function(i)
  return vim.fn.strwidth(i.hint[1] .. i.hint[2])
end, center)))

-- Menu lines are drawn narrower than they are here (the plugin trims the
-- 4 cells after the description) plus the hint, so center that width.
local function is_menu_line(line)
  return vim.iter(center):any(function(i) return line:find(i.icon .. i.desc, 1, true) ~= nil end)
end

require("dashboard.utils").center_align = function(lines)
  local width = vim.api.nvim_win_get_width(dashboard_win() or 0)
  return vim.tbl_map(function(line)
    local w = vim.api.nvim_strwidth(line)
    if is_menu_line(line) then w = w - 4 + 2 + hint_width end
    return (" "):rep(math.max(0, math.floor((width - w) / 2))) .. line
  end, lines)
end

local dashboard_group = vim.api.nvim_create_augroup("user-dashboard", { clear = true })
vim.api.nvim_create_autocmd("WinResized", {
  group = dashboard_group,
  callback = function()
    local win = dashboard_win()
    if win and vim.tbl_contains(vim.v.event.windows, win) then
      -- The dashboard re-renders itself on VimResized
      vim.api.nvim_win_call(win, function()
        vim.api.nvim_exec_autocmds("VimResized", { buffer = vim.api.nvim_win_get_buf(win) })
      end)
    end
  end,
})

vim.api.nvim_create_autocmd("User", {
  group = dashboard_group,
  pattern = "DashboardLoaded",
  callback = function()
    local win = dashboard_win()
    if not win then return end
    local buf = vim.api.nvim_win_get_buf(win)
    vim.api.nvim_buf_clear_namespace(buf, hint_ns, 0, -1)
    for lnum, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
      for _, i in ipairs(center) do
        if line:find(i.icon .. i.desc, 1, true) then
          local pad = hint_width - vim.fn.strwidth(i.hint[1] .. i.hint[2]) + 2
          vim.api.nvim_buf_set_extmark(buf, hint_ns, lnum - 1, 0, {
            virt_text_pos = "eol",
            virt_text = { { (" "):rep(pad) }, { i.hint[1], "DashboardShortCut" }, { i.hint[2], "DashboardKey" } },
          })
        end
      end
    end
  end,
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
