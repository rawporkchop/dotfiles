-- Treesitter: highlighting, indentation, folds.
-- Uses the `main` branch of nvim-treesitter (the old `master` branch is frozen).
-- Requires the `tree-sitter` CLI and a C compiler to build parsers.

vim.pack.add({ { src = gh('nvim-treesitter/nvim-treesitter'), version = 'main' } })

local ts = require('nvim-treesitter')

-- Parsers to always have. Others install automatically the first time you
-- open a file of that type.
ts.install({
  'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline',
  'query', 'vim', 'vimdoc',
  'cpp', 'typescript', 'tsx', 'javascript', 'json', 'css', 'typst', 'asm',
})

local function attach(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if not vim.treesitter.language.add(lang) then return end

  vim.treesitter.start(buf, lang)

  -- Treesitter folds (all open on load thanks to foldlevelstart = 99)
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.wo[win][0].foldmethod = 'expr'
    vim.wo[win][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  end

  if vim.treesitter.query.get(lang, 'indents') then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local available = ts.get_available()

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-treesitter', { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang then return end

    if vim.tbl_contains(ts.get_installed('parsers'), lang) then
      attach(ev.buf, lang)
    elseif vim.tbl_contains(available, lang) then
      ts.install(lang):await(function() attach(ev.buf, lang) end)
    else
      attach(ev.buf, lang) -- parser may come from elsewhere (e.g. bundled)
    end
  end,
})
