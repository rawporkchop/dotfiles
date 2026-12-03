-- Formatting with conform.nvim. Install formatters via `tools` in plugins/lsp.lua.
-- Filetypes without a formatter listed here fall back to the LSP's formatter
-- (e.g. Typst via tinymist/typstyle).

vim.pack.add({ gh("stevearc/conform.nvim") })

local prettier = { "prettierd", "prettier", stop_after_first = true }
local width = require("config.filetypes").width

-- True if a project config file exists at or above the buffer's directory,
-- in which case the project's style wins over our indent rules.
local function has_project_config(ctx, names)
  return vim.fs.find(names, { upward = true, path = ctx.dirname })[1] ~= nil
end

local prettier_configs = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.json5",
  ".prettierrc.yaml",
  ".prettierrc.yml",
  ".prettierrc.toml",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  ".prettierrc.ts",
  ".prettierrc.cts",
  ".prettierrc.mts",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
  "prettier.config.ts",
  "prettier.config.cts",
  "prettier.config.mts",
}

-- Config files that opt a project into format on save, per filetype.
-- Filetypes not listed here never format on save.
local format_configs = {
  lua = { "stylua.toml", ".stylua.toml" },
  c = { ".clang-format", "_clang-format" },
  cpp = { ".clang-format", "_clang-format" },
}
for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "css", "html" }) do
  format_configs[ft] = prettier_configs
end

-- Prettier can also be configured via a "prettier" key in package.json.
local function package_json_has_prettier(dir)
  for _, file in ipairs(vim.fs.find("package.json", { upward = true, path = dir, limit = math.huge })) do
    local ok, json = pcall(vim.json.decode, table.concat(vim.fn.readfile(file), "\n"))
    if ok and type(json) == "table" and json.prettier ~= nil then
      return true
    end
  end
  return false
end

local function has_format_config(buf)
  local names = format_configs[vim.bo[buf].filetype]
  if not names then
    return false
  end
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
  if vim.fs.find(names, { upward = true, path = dir })[1] then
    return true
  end
  return names == prettier_configs and package_json_has_prettier(dir)
end

require("conform").setup({
  notify_on_error = true,
  -- Format on save only in projects with a formatter config for the filetype
  -- (see format_configs), to avoid noisy diffs in other people's repos.
  -- <leader>f still formats anywhere. Toggle with <leader>tf.
  format_on_save = function(buf)
    if vim.g.disable_autoformat or not has_format_config(buf) then
      return
    end
    return { timeout_ms = 500, lsp_format = "fallback" }
  end,
  formatters_by_ft = {
    lua = { "stylua" },
    -- Never fall back to clangd's formatter: it ignores our indent rules
    -- (always LLVM / 2 spaces). If clang-format is missing, warn instead.
    cpp = { "clang-format", lsp_format = "never" },
    c = { "clang-format", lsp_format = "never" },
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    json = prettier,
    css = prettier,
    html = prettier,
  },
  -- Make formatters follow the indent rules in config/filetypes.lua.
  -- (prettier and typstyle already default to 2 spaces, matching the rules.)
  formatters = {
    ["clang-format"] = {
      prepend_args = function(_, ctx)
        if has_project_config(ctx, { ".clang-format", "_clang-format" }) then
          return {}
        end
        local w = width(ctx.buf)
        return {
          ("--style={BasedOnStyle: LLVM, IndentWidth: %d, TabWidth: %d, UseTab: Never, PointerAlignment: Left}"):format(
            w,
            w
          ),
        }
      end,
    },
    stylua = {
      prepend_args = function(_, ctx)
        if has_project_config(ctx, { "stylua.toml", ".stylua.toml" }) then
          return {}
        end
        return { "--indent-type", "Spaces", "--indent-width", tostring(width(ctx.buf)) }
      end,
    },
  },
})

-- Warn (once per session) when clang-format isn't installed yet.
local warned = false
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp" },
  callback = function()
    if warned or vim.fn.executable("clang-format") == 1 then
      return
    end
    warned = true
    vim.notify(
      "clang-format not found: C/C++ formatting is off.\nInstall it with :MasonInstall clang-format",
      vim.log.levels.WARN
    )
  end,
})

vim.keymap.set({ "n", "v" }, "<leader>f", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "[F]ormat buffer" })

vim.keymap.set("n", "<leader>tf", function()
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify("Format on save " .. (vim.g.disable_autoformat and "disabled" or "enabled"))
end, { desc = "[T]oggle [F]ormat on save" })
