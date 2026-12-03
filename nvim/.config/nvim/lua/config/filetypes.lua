-- Custom filetype detection and per-language indentation.
-- The `indent` table below is the single source of truth: editor settings,
-- guess-indent and formatters (plugins/format.lua) all follow it.

local M = {}

vim.filetype.add({
  extension = {
    tpp = 'cpp', -- C++ template implementation files
    asm = 'mips',
  },
})

-- No MIPS parser exists; highlight MIPS files with the generic asm parser.
vim.treesitter.language.register('asm', 'mips')

-- Indent width (spaces) per filetype. Add filetypes here to pin their indent.
M.indent = {
  c = 4,
  cpp = 4,
  lua = 2,
  typst = 2,
  typescript = 2,
  typescriptreact = 2,
  javascript = 2,
  javascriptreact = 2,
  css = 2,
}

--- Indent width for a buffer: a project's .editorconfig wins, then the rule,
--- else the buffer's shiftwidth.
function M.width(buf)
  local ec = vim.b[buf].editorconfig
  if ec and tonumber(ec.indent_size) then return tonumber(ec.indent_size) end
  return M.indent[vim.bo[buf].filetype] or vim.bo[buf].shiftwidth
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-indent', { clear = true }),
  pattern = vim.tbl_keys(M.indent),
  callback = function(ev)
    -- A project's .editorconfig sets indent itself; don't override it.
    local ec = vim.b[ev.buf].editorconfig
    if ec and (ec.indent_size or ec.indent_style) then return end
    local w = M.indent[ev.match]
    vim.bo[ev.buf].expandtab = true
    vim.bo[ev.buf].tabstop = w
    vim.bo[ev.buf].shiftwidth = w
    vim.bo[ev.buf].softtabstop = w
  end,
})

return M
