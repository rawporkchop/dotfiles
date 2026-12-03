-- Debugging: nvim-dap + dap-ui + inline variable values + Telescope pickers.
--
-- Stepping during a debug session (arrows only work while a session runs):
--   →  step over      ↓  step into      ↑  step out      ←  run to cursor
--   F5 continue  F10 over  F11 into  F12 out  S-F5 stop
--
-- Adapters are run from Mason's bin dir. Mason installs them via `tools` in
-- plugins/lsp.lua (debugpy, js-debug-adapter, codelldb; delve needs Go).

vim.pack.add({
  gh('mfussenegger/nvim-dap'),
  gh('nvim-neotest/nvim-nio'),
  gh('rcarriga/nvim-dap-ui'),
  gh('theHamsta/nvim-dap-virtual-text'),
  gh('nvim-telescope/telescope-dap.nvim'),
})

local dap = require('dap')
local dapui = require('dapui')
local map = vim.keymap.set

-- [[ Keymaps ]]
-- Breakpoints
map('n', '<leader>db', dap.toggle_breakpoint, { desc = '[D]ebug: Toggle [B]reakpoint' })
map('n', '<leader>dB', function() dap.set_breakpoint(vim.fn.input('Breakpoint condition: ')) end,
  { desc = '[D]ebug: Conditional [B]reakpoint' })
map('n', '<leader>dl', function() dap.set_breakpoint(nil, nil, vim.fn.input('Log point message: ')) end,
  { desc = '[D]ebug: [L]og point' })
map('n', '<leader>dL', dap.list_breakpoints, { desc = '[D]ebug: [L]ist breakpoints (quickfix)' })
map('n', '<leader>dX', dap.clear_breakpoints, { desc = '[D]ebug: Clear all breakpoints' })

-- Session
map('n', '<leader>dc', dap.continue, { desc = '[D]ebug: [C]ontinue / start' })
map('n', '<leader>dC', dap.run_to_cursor, { desc = '[D]ebug: Run to [C]ursor' })
map('n', '<leader>dq', dap.terminate, { desc = '[D]ebug: [Q]uit' })
map('n', '<leader>dr', dap.restart, { desc = '[D]ebug: [R]estart' })
map('n', '<leader>dp', dap.pause, { desc = '[D]ebug: [P]ause' })
map('n', '<leader>dR', dap.repl.toggle, { desc = '[D]ebug: Toggle [R]EPL' })
map('n', '<leader>d.', dap.run_last, { desc = '[D]ebug: Re-run last' })

-- F-keys (always available)
map('n', '<F5>', dap.continue, { desc = 'Debug: Continue' })
map('n', '<F10>', dap.step_over, { desc = 'Debug: Step over' })
map('n', '<F11>', dap.step_into, { desc = 'Debug: Step into' })
map('n', '<F12>', dap.step_out, { desc = 'Debug: Step out' })
map('n', '<S-F5>', dap.terminate, { desc = 'Debug: Stop' })

-- UI
map('n', '<leader>du', dapui.toggle, { desc = '[D]ebug: Toggle [U]I' })
map({ 'n', 'v' }, '<leader>de', function() dapui.eval() end, { desc = '[D]ebug: [E]val under cursor' })

-- Telescope pickers
local function tdap(picker) return function() require('telescope').extensions.dap[picker]() end end
map('n', '<leader>dfc', tdap('commands'), { desc = '[D]ebug [F]ind: [C]ommands' })
map('n', '<leader>dfb', tdap('list_breakpoints'), { desc = '[D]ebug [F]ind: [B]reakpoints' })
map('n', '<leader>dfv', tdap('variables'), { desc = '[D]ebug [F]ind: [V]ariables' })
map('n', '<leader>dff', tdap('frames'), { desc = '[D]ebug [F]ind: [F]rames' })

-- [[ Arrow-key stepping, only while a session is running ]]
local arrows = {
  ['<Right>'] = { dap.step_over, 'Debug: Step over' },
  ['<Down>'] = { dap.step_into, 'Debug: Step into' },
  ['<Up>'] = { dap.step_out, 'Debug: Step out' },
  ['<Left>'] = { dap.run_to_cursor, 'Debug: Run to cursor' },
}
local arrows_on = false

local function enable_arrows()
  if arrows_on then return end
  for key, m in pairs(arrows) do map('n', key, m[1], { desc = m[2] }) end
  arrows_on = true
end

local function disable_arrows()
  if not arrows_on then return end
  for key in pairs(arrows) do pcall(vim.keymap.del, 'n', key) end
  arrows_on = false
end

-- [[ Signs ]]
local signs = {
  DapBreakpoint = { '●', '#e06c75' },
  DapBreakpointCondition = { '◆', '#e5c07b' },
  DapLogPoint = { '▲', '#61afef' },
  DapStopped = { '▶', '#98c379' },
  DapBreakpointRejected = { '✗', '#888888' },
}
for name, s in pairs(signs) do
  vim.fn.sign_define(name, {
    text = s[1], texthl = name, numhl = name,
    linehl = name == 'DapStopped' and 'DapStoppedLine' or '',
  })
end

-- Colorschemes clear custom highlights, so reapply them on every reload.
local function dap_hl()
  for name, s in pairs(signs) do vim.api.nvim_set_hl(0, name, { fg = s[2] }) end
  vim.api.nvim_set_hl(0, 'DapStoppedLine', { bg = '#3c3836' })
end
dap_hl()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('user-dap-hl', { clear = true }),
  callback = dap_hl,
})

-- [[ dap-ui ]]
dapui.setup({
  icons = { expanded = '▾', collapsed = '▸', current_frame = '▶' },
  mappings = {
    expand = { '<CR>', '<2-LeftMouse>' },
    open = 'o', remove = 'd', edit = 'e', repl = 'r', toggle = 't',
  },
  layouts = {
    {
      elements = {
        { id = 'scopes', size = 0.40 },
        { id = 'breakpoints', size = 0.20 },
        { id = 'stacks', size = 0.25 },
        { id = 'watches', size = 0.15 },
      },
      size = 45,
      position = 'right',
    },
    {
      elements = { { id = 'repl', size = 0.55 }, { id = 'console', size = 0.45 } },
      size = 12,
      position = 'bottom',
    },
  },
  controls = {
    enabled = true,
    element = 'repl',
    icons = {
      pause = '', play = '', step_into = '', step_over = '', step_out = '',
      step_back = '', run_last = '↺', terminate = '', disconnect = '',
    },
  },
  floating = { max_height = 0.9, max_width = 0.8, border = 'rounded', mappings = { close = { 'q', '<Esc>' } } },
  windows = { indent = 1 },
  render = { max_value_lines = 100, indent = 1 },
})

-- Open UI + arrow keys when a session starts; close both when it ends.
dap.listeners.after.event_initialized['user'] = function()
  dapui.open()
  enable_arrows()
end
local function on_end()
  dapui.close()
  disable_arrows()
end
dap.listeners.before.event_terminated['user'] = on_end
dap.listeners.before.event_exited['user'] = on_end
dap.listeners.before.disconnect['user'] = disable_arrows

-- [[ Inline variable values ]]
require('nvim-dap-virtual-text').setup({
  highlight_changed_variables = true,
  show_stop_reason = true,
  only_first_definition = true,
  virt_text_pos = 'inline',
  display_callback = function(variable, _, _, _, options)
    if options.virt_text_pos == 'inline' then return ' = ' .. variable.value end
    return variable.name .. ' = ' .. variable.value
  end,
})

require('telescope').load_extension('dap')

-- [[ Adapters ]]
-- Mason's bin/ holds stable launcher commands, unlike the package internals.
local bin = vim.fn.stdpath('data') .. '/mason/bin'

-- Python (debugpy)
dap.adapters.python = function(cb, config)
  if config.request == 'attach' then
    local c = config.connect or config
    cb({ type = 'server', port = assert(c.port, '`connect.port` is required'), host = c.host or '127.0.0.1',
      options = { source_filetype = 'python' } })
  else
    cb({ type = 'executable', command = bin .. '/debugpy-adapter', options = { source_filetype = 'python' } })
  end
end

local function python_path()
  local venv = os.getenv('VIRTUAL_ENV') or os.getenv('CONDA_PREFIX')
  if venv then return venv .. '/bin/python' end
  return vim.fn.exepath('python3') ~= '' and vim.fn.exepath('python3') or 'python'
end

dap.configurations.python = {
  { type = 'python', request = 'launch', name = 'Launch file', program = '${file}', pythonPath = python_path },
  {
    type = 'python', request = 'launch', name = 'Launch file with arguments', program = '${file}',
    args = function() return vim.split(vim.fn.input('Arguments: '), ' ', { trimempty = true }) end,
    pythonPath = python_path,
  },
  { type = 'python', request = 'attach', name = 'Attach remote (localhost:5678)', connect = { host = '127.0.0.1', port = 5678 } },
}

-- JavaScript / TypeScript (js-debug-adapter)
for _, t in ipairs({ 'node', 'chrome', 'pwa-node', 'pwa-chrome', 'pwa-msedge', 'node-terminal', 'pwa-extensionHost' }) do
  dap.adapters[t] = {
    type = 'server', host = 'localhost', port = '${port}',
    executable = { command = bin .. '/js-debug-adapter', args = { '${port}' } },
  }
end
for _, ft in ipairs({ 'javascript', 'typescript', 'javascriptreact', 'typescriptreact' }) do
  dap.configurations[ft] = {
    { type = 'pwa-node', request = 'launch', name = 'Launch (Node)', program = '${file}', cwd = '${workspaceFolder}' },
    { type = 'pwa-node', request = 'attach', name = 'Attach (Node)', processId = require('dap.utils').pick_process, cwd = '${workspaceFolder}' },
    {
      type = 'pwa-chrome', request = 'launch', name = 'Launch Chrome', url = 'http://localhost:3000',
      webRoot = '${workspaceFolder}', userDataDir = '${workspaceFolder}/.vscode/vscode-chrome-debug-userdatadir',
    },
  }
end

-- Go (delve)
dap.adapters.go = {
  type = 'server', port = '${port}',
  executable = { command = bin .. '/dlv', args = { 'dap', '-l', '127.0.0.1:${port}' } },
}
dap.configurations.go = {
  { type = 'go', name = 'Launch file', request = 'launch', program = '${file}' },
  { type = 'go', name = 'Launch package', request = 'launch', program = '${workspaceFolder}' },
  { type = 'go', name = 'Attach process', request = 'attach', mode = 'local', processId = require('dap.utils').pick_process },
  { type = 'go', name = 'Debug test', request = 'launch', mode = 'test', program = '${file}' },
  { type = 'go', name = 'Debug test (go.mod)', request = 'launch', mode = 'test', program = './${relativeFileDirname}' },
}

-- C / C++ / Rust (codelldb)
dap.adapters.codelldb = {
  type = 'server', port = '${port}',
  executable = { command = bin .. '/codelldb', args = { '--port', '${port}' } },
}
for _, lang in ipairs({ 'c', 'cpp', 'rust' }) do
  dap.configurations[lang] = {
    {
      type = 'codelldb', request = 'launch', name = 'Launch executable', cwd = '${workspaceFolder}',
      program = function() return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file') end,
      stopOnEntry = false, args = {},
    },
    { type = 'codelldb', request = 'attach', name = 'Attach to process', pid = require('dap.utils').pick_process, cwd = '${workspaceFolder}' },
  }
end
