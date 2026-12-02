-- .tpp files are detected as C++ (lua/config/filetypes.lua), so clangd
-- handles them without extra flags.
return {
  cmd = { 'clangd', '--background-index', '--clang-tidy' },
}
