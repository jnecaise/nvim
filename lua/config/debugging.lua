local M = {}

M.packages = {
  'codelldb',
  'debugpy',
  'js-debug-adapter',
  'firefox-debug-adapter',
  'local-lua-debugger-vscode',
  'bash-debug-adapter',
  'java-debug-adapter',
  'kotlin-debug-adapter',
  'cortex-debug',
  'cpptools',
}

local function mason()
  return require('mason.settings').current.install_root_dir
end

local function exists(path)
  return path and vim.fn.filereadable(path) == 1
end

local function command(name)
  local path = vim.fn.exepath(name)
  return path ~= '' and path or name
end

function M.root()
  local filename = vim.api.nvim_buf_get_name(0)
  return vim.fs.root(filename, {
    '.git',
    'Cargo.toml',
    'pyproject.toml',
    'package.json',
    'pom.xml',
    'settings.gradle',
    'build.gradle',
    'CMakeLists.txt',
    'Project.toml',
    'ansible.cfg',
  }) or (filename ~= '' and vim.fs.dirname(filename) or vim.fn.getcwd())
end

function M.prompt(label, default, completion)
  local ok, value =
    pcall(vim.fn.input, { prompt = label, default = default or '', completion = completion })
  if not ok or value == '' then
    return require('dap').ABORT
  end
  return value
end

function M.args()
  local text = M.prompt('Arguments as JSON array: ', '[]')
  if text == require('dap').ABORT then
    return text
  end
  local ok, value = pcall(vim.json.decode, text)
  if
    not ok
    or not vim.islist(value)
    or vim.iter(value):any(function(v)
      return type(v) ~= 'string'
    end)
  then
    vim.notify(
      'Arguments must be a JSON array of strings, for example ["--flag", "two words"].',
      vim.log.levels.ERROR
    )
    return require('dap').ABORT
  end
  return value
end

function M.program()
  return M.prompt('Executable (build with debug symbols first): ', M.root() .. '/', 'file')
end

function M.python()
  local roots = {
    vim.env.VIRTUAL_ENV or '',
    vim.env.CONDA_PREFIX or '',
    M.root() .. '/.venv',
    M.root() .. '/venv',
  }
  for _, root in ipairs(roots) do
    local path = root .. (vim.fn.has('win32') == 1 and '/Scripts/python.exe' or '/bin/python')
    if root ~= '' and vim.fn.executable(path) == 1 then
      return path
    end
  end
  return command('python3')
end

function M.bash()
  if vim.env.NVIM_DEBUG_BASH and vim.fn.executable(vim.env.NVIM_DEBUG_BASH) == 1 then
    return vim.env.NVIM_DEBUG_BASH
  end
  for _, path in ipairs({ '/opt/homebrew/bin/bash', '/usr/local/bin/bash' }) do
    if vim.fn.executable(path) == 1 then
      return path
    end
  end
  return command('bash')
end

function M.ansibug_python()
  return vim.env.ANSIBUG_PYTHON or (vim.fn.stdpath('data') .. '/debug/ansibug/bin/python')
end

local function tcp(callback, config, default_port)
  callback({
    type = 'server',
    host = config.host or '127.0.0.1',
    port = config.port or default_port,
  })
end

function M.setup_adapters()
  local dap = require('dap')
  dap.adapters.codelldb = {
    type = 'server',
    host = '127.0.0.1',
    port = '${port}',
    executable = { command = command('codelldb'), args = { '--port', '${port}' } },
  }
  local lldb = vim.fn.exepath('lldb-dap')
  if lldb == '' then
    lldb = '/Applications/Xcode.app/Contents/Developer/usr/bin/lldb-dap'
  end
  dap.adapters.lldb = { type = 'executable', command = lldb }
  dap.adapters.cmake = function(callback, config)
    local args = { '--debugger', '--debugger-pipe', '${pipe}' }
    if config.script then
      vim.list_extend(args, { '-P', config.script })
    else
      vim.list_extend(args, { '-S', config.sourceDir or M.root(), '-B', config.buildDir })
    end
    callback({
      type = 'pipe',
      pipe = '${pipe}',
      executable = { command = command('cmake'), args = args },
    })
  end
  dap.adapters.gdb = {
    type = 'executable',
    command = command('gdb'),
    args = { '--quiet', '--nx', '--interpreter=dap' },
  }
  dap.adapters.cppdbg = { type = 'executable', command = command('OpenDebugAD7'), id = 'cppdbg' }
  dap.adapters['cortex-debug'] = {
    type = 'executable',
    command = command('node'),
    args = { mason() .. '/packages/cortex-debug/extension/dist/debugadapter.js' },
  }
  dap.adapters.debugpy = function(callback, config)
    if config.request == 'attach' then
      local connection = config.connect or { host = '127.0.0.1', port = 5678 }
      callback({ type = 'server', host = connection.host, port = connection.port })
    else
      callback({ type = 'executable', command = command('debugpy-adapter') })
    end
  end
  dap.adapters.python = dap.adapters.debugpy
  local js = {
    type = 'server',
    host = '127.0.0.1',
    port = '${port}',
    executable = {
      command = command('js-debug-adapter'),
      args = { '${port}', '127.0.0.1' },
    },
  }
  for _, name in ipairs({ 'pwa-node', 'pwa-chrome', 'pwa-msedge', 'node', 'chrome', 'msedge' }) do
    dap.adapters[name] = vim.deepcopy(js)
  end
  dap.adapters.firefox = { type = 'executable', command = command('firefox-debug-adapter') }
  dap.adapters['lua-local'] = {
    type = 'executable',
    command = command('node'),
    args = {
      mason() .. '/packages/local-lua-debugger-vscode/extension/extension/debugAdapter.js',
    },
  }
  dap.adapters['lua-local'].enrich_config = function(config, on_config)
    local expanded = vim.deepcopy(config)
    expanded.extensionPath = expanded.extensionPath
      or mason() .. '/packages/local-lua-debugger-vscode/extension'
    on_config(expanded)
  end
  dap.adapters.nlua = function(callback, config)
    tcp(callback, config, 8086)
  end
  dap.adapters.bashdb = { type = 'executable', command = command('bash-debug-adapter') }
  dap.adapters.bash = dap.adapters.bashdb
  dap.adapters.kotlin = {
    type = 'executable',
    command = command('kotlin-debug-adapter'),
    args = { '--interpreter=vscode' },
  }
  dap.adapters.ansibug =
    { type = 'executable', command = M.ansibug_python(), args = { '-m', 'ansibug', 'dap' } }
  -- Optional runtimes are never installed or started merely by opening a file.
  dap.adapters.julia = {
    type = 'server',
    host = '127.0.0.1',
    port = '${port}',
    executable = {
      command = command('julia'),
      args = {
        '--startup-file=no',
        '--history-file=no',
        '--project=' .. (vim.env.JULIA_DEBUG_PROJECT or vim.fn.stdpath('data') .. '/debug/julia'),
        vim.fn.stdpath('config') .. '/scripts/julia-debug.jl',
        '${port}',
      },
    },
  }
  dap.adapters.prolog = { type = 'executable', command = command('swipl_debug_adapter') }
  dap.adapters.tclpro =
    { type = 'executable', command = vim.env.TCL_DEBUG_ADAPTER or 'tclpro-debug-adapter' }
  dap.adapters.r = function(callback, config)
    tcp(callback, config, 18721)
  end
  require('jdtls').setup_dap({ hotcodereplace = 'auto' })
end

function M.setup_configurations()
  local dap = require('dap')
  local native_type = vim.fn.has('macunix') == 1 and 'lldb' or 'codelldb'
  local native = {
    {
      name = 'Native: launch executable (LLDB)',
      type = native_type,
      request = 'launch',
      program = M.program,
      args = M.args,
      cwd = M.root,
      stopOnEntry = false,
      terminal = 'integrated',
      runInTerminal = true,
    },
    {
      name = 'Native: attach to local process (LLDB)',
      type = native_type,
      request = 'attach',
      pid = require('dap.utils').pick_process,
      cwd = M.root,
    },
  }
  for _, ft in ipairs({
    'c',
    'cpp',
    'rust',
    'asm',
    'vmasm',
    'fortran',
    'ada',
    'pascal',
    'cobol',
    'modula2',
  }) do
    dap.configurations[ft] = vim.deepcopy(native)
    if vim.tbl_contains({ 'fortran', 'ada', 'pascal', 'cobol', 'modula2' }, ft) then
      if vim.fn.has('macunix') == 1 then
        for _, configuration in ipairs(dap.configurations[ft]) do
          configuration.name = ft
            .. ': '
            .. configuration.name
            .. ' (source stepping; language inspection limited)'
        end
      else
        for _, configuration in ipairs(dap.configurations[ft]) do
          configuration.type = 'gdb'
        end
      end
    end
  end
  dap.configurations.cuda = {
    {
      name = 'CUDA host code: launch executable (LLDB; no GPU debugging)',
      type = native_type,
      request = 'launch',
      program = M.program,
      args = M.args,
      cwd = M.root,
      terminal = 'integrated',
      runInTerminal = true,
    },
  }
  dap.configurations.swift = {
    {
      name = 'Swift: launch executable (Xcode LLDB)',
      type = 'lldb',
      request = 'launch',
      program = M.program,
      args = M.args,
      cwd = M.root,
      stopOnEntry = false,
      runInTerminal = true,
    },
  }
  dap.configurations.cmake = {
    {
      name = 'CMake: debug configure',
      type = 'cmake',
      request = 'launch',
      sourceDir = M.root,
      buildDir = function()
        return M.prompt('Debug build directory: ', M.root() .. '/build-debug', 'dir')
      end,
      cwd = M.root,
    },
    {
      name = 'CMake: debug current standalone script',
      type = 'cmake',
      request = 'launch',
      script = '${file}',
      cwd = M.root,
    },
  }
  dap.configurations.python = {
    {
      name = 'Python: current file',
      type = 'debugpy',
      request = 'launch',
      program = '${file}',
      python = function()
        return { M.python() }
      end,
      args = M.args,
      cwd = M.root,
      console = 'integratedTerminal',
      justMyCode = true,
    },
    {
      name = 'Python: module',
      type = 'debugpy',
      request = 'launch',
      module = function()
        return M.prompt('Module (for example pytest): ')
      end,
      python = function()
        return { M.python() }
      end,
      args = M.args,
      cwd = M.root,
      console = 'integratedTerminal',
      justMyCode = true,
    },
    {
      name = 'Python: attach to localhost:5678',
      type = 'debugpy',
      request = 'attach',
      connect = { host = '127.0.0.1', port = 5678 },
      justMyCode = true,
    },
  }
  local web = {
    {
      name = 'Node: current JavaScript file',
      type = 'pwa-node',
      request = 'launch',
      program = '${file}',
      args = M.args,
      cwd = M.root,
      sourceMaps = true,
      console = 'integratedTerminal',
    },
    {
      name = 'Node: attach to inspector localhost:9229',
      type = 'pwa-node',
      request = 'attach',
      address = '127.0.0.1',
      port = 9229,
      cwd = M.root,
      sourceMaps = true,
    },
    {
      name = 'Chrome: debug local web application',
      type = 'pwa-chrome',
      request = 'launch',
      url = function()
        return M.prompt('Application URL: ', 'http://localhost:3000')
      end,
      webRoot = M.root,
      sourceMaps = true,
    },
    {
      name = 'Firefox: debug local web application',
      type = 'firefox',
      request = 'launch',
      url = function()
        return M.prompt('Application URL: ', 'http://localhost:3000')
      end,
      webRoot = M.root,
    },
  }
  dap.configurations.javascript = vim.deepcopy(web)
  dap.configurations.javascriptreact = vim.deepcopy(web)
  for _, ft in ipairs({ 'typescript', 'typescriptreact' }) do
    dap.configurations[ft] = {
      {
        name = 'TypeScript: launch compiled JavaScript (source maps)',
        type = 'pwa-node',
        request = 'launch',
        program = function()
          return M.prompt('Compiled JavaScript entry: ', M.root() .. '/dist/', 'file')
        end,
        args = M.args,
        cwd = M.root,
        sourceMaps = true,
        outFiles = { '${workspaceFolder}/dist/**/*.js', '${workspaceFolder}/build/**/*.js' },
        console = 'integratedTerminal',
      },
      vim.deepcopy(web[2]),
      vim.deepcopy(web[3]),
      vim.deepcopy(web[4]),
    }
  end
  for _, ft in ipairs({ 'html', 'css', 'scss', 'less' }) do
    dap.configurations[ft] = { vim.deepcopy(web[3]), vim.deepcopy(web[4]) }
  end
  dap.configurations.lua = {
    {
      name = 'Lua script: current file (LuaJIT / supported interpreter)',
      type = 'lua-local',
      request = 'launch',
      cwd = M.root,
      program = { lua = vim.env.NVIM_DEBUG_LUA or command('luajit'), file = '${file}' },
      args = M.args,
    },
    {
      name = 'Neovim Lua: attach to OSV localhost:8086',
      type = 'nlua',
      request = 'attach',
      port = 8086,
    },
  }
  dap.configurations.sh = {
    {
      name = 'Bash: current script (Bash 4+)',
      type = 'bashdb',
      request = 'launch',
      program = '${file}',
      cwd = M.root,
      args = M.args,
      pathBash = M.bash(),
      pathBashdb = mason() .. '/opt/bashdb/bashdb',
      pathBashdbLib = mason() .. '/opt/bashdb',
      pathCat = command('cat'),
      pathMkfifo = command('mkfifo'),
      pathPkill = command('pkill'),
      terminalKind = 'integrated',
      env = vim.empty_dict(),
    },
  }
  dap.configurations.bash = vim.deepcopy(dap.configurations.sh)
  dap.configurations.java = {
    {
      name = 'Java: attach to JVM localhost:5005',
      type = 'java',
      request = 'attach',
      hostName = '127.0.0.1',
      port = 5005,
      cwd = M.root,
    },
  }
  -- nvim-jdtls discovers Java main classes on F5 using the active JDT project.
  dap.configurations.kotlin = {
    {
      name = 'Kotlin/JVM: launch main class',
      type = 'kotlin',
      request = 'launch',
      projectRoot = M.root,
      mainClass = function()
        return M.prompt('Main class (for example example.MainKt): ')
      end,
      args = M.args,
      cwd = M.root,
      enableJsonLogging = false,
    },
    {
      name = 'Kotlin/JVM: attach to JVM localhost:5005',
      type = 'kotlin',
      request = 'attach',
      hostName = '127.0.0.1',
      port = 5005,
      projectRoot = M.root,
    },
  }
  dap.configurations['yaml.ansible'] = {
    {
      name = 'Ansible: current playbook',
      type = 'ansibug',
      request = 'launch',
      playbook = '${file}',
      args = M.args,
      cwd = M.root,
    },
  }
  dap.configurations.julia = {
    {
      name = 'Julia: current file (DebugAdapter.jl required)',
      type = 'julia',
      request = 'launch',
      program = '${file}',
      cwd = M.root,
      args = M.args,
      stopOnEntry = false,
    },
  }
  dap.configurations.prolog = {
    {
      name = 'SWI-Prolog: launch goal (debug_adapter pack required)',
      type = 'prolog',
      request = 'launch',
      cwd = M.root,
      program = '${file}',
      goal = function()
        return M.prompt('Prolog goal: ', 'main')
      end,
    },
  }
  dap.configurations.tcl = {
    {
      name = 'Tcl: launch with TclProDebug (external adapter required)',
      type = 'tclpro',
      request = 'launch',
      target = '${file}',
      tclsh = command('tclsh'),
      cwd = M.root,
      args = M.args,
    },
  }
  dap.configurations.r = {
    {
      name = 'R: experimental attach to vscDebugger localhost:18721',
      type = 'r',
      request = 'attach',
      host = '127.0.0.1',
      port = 18721,
      useCustomSocket = false,
    },
  }
end

function M.setup_project_configs()
  local dap = require('dap')
  dap.providers.configs['user.project-launch'] = function(bufnr)
    local filename = vim.api.nvim_buf_get_name(bufnr)
    if filename == '' then
      return {}
    end
    local found = vim.fs.find(
      '.vscode/launch.json',
      { path = vim.fs.dirname(filename), upward = true, type = 'file' }
    )[1]
    if
      not found
      or vim.fs.normalize(found) == vim.fs.normalize(vim.fn.getcwd() .. '/.vscode/launch.json')
    then
      return {}
    end
    local root = vim.fs.dirname(vim.fs.dirname(found))
    local function expand(value)
      if type(value) == 'table' then
        for key, item in pairs(value) do
          value[key] = expand(item)
        end
      elseif type(value) == 'string' then
        value = value:gsub('%${workspaceFolder}', function()
          return root
        end)
      end
      return value
    end
    return expand(require('dap.ext.vscode').getconfigs(found))
  end
end

function M.info_lines()
  local paths = {
    { 'CodeLLDB native', command('codelldb') },
    { 'Xcode LLDB-DAP', require('dap').adapters.lldb.command },
    { 'Python debugpy', command('debugpy-adapter') },
    { 'JavaScript/TypeScript', command('js-debug-adapter') },
    { 'Firefox', command('firefox-debug-adapter') },
    {
      'Lua adapter',
      mason() .. '/packages/local-lua-debugger-vscode/extension/extension/debugAdapter.js',
    },
    { 'Bash adapter', command('bash-debug-adapter') },
    { 'Bash interpreter (4+)', M.bash() },
    {
      'Java debug bundle',
      mason() .. '/share/java-debug-adapter/com.microsoft.java.debug.plugin.jar',
    },
    { 'Kotlin/JVM', command('kotlin-debug-adapter') },
    { 'Ansible (isolated Python)', M.ansibug_python() },
    { 'CMake script/configure debugger', command('cmake') },
    { 'GDB (target compatibility required)', command('gdb') },
    { 'GDB/MI + CUDA adapter', command('OpenDebugAD7') },
    {
      'Cortex embedded adapter',
      mason() .. '/packages/cortex-debug/extension/dist/debugadapter.js',
    },
    { 'R runtime + vscDebugger', command('R') },
    { 'Julia runtime + DebugAdapter.jl', command('julia') },
    { 'SWI-Prolog debug_adapter', command('swipl_debug_adapter') },
    { 'TclProDebug (manual)', vim.env.TCL_DEBUG_ADAPTER or 'tclpro-debug-adapter' },
  }
  local lines = {
    'Debugging availability (paths found do not prove target/OS compatibility)',
    '',
    ':DebugInstall installs Mason adapters. :Debugging opens the coverage/setup guide.',
    'F5 starts/continues; build compiled targets with symbols before launching.',
    '',
  }
  for _, entry in ipairs(paths) do
    table.insert(
      lines,
      string.format(
        '%-36s %s',
        entry[1],
        (exists(entry[2]) or vim.fn.executable(entry[2]) == 1) and entry[2]
          or ('missing: ' .. entry[2])
      )
    )
  end
  table.insert(lines, '')
  table.insert(
    lines,
    'Java requires the active jdtls client with java-debug bundle loaded. Restart Neovim after installation.'
  )
  table.insert(
    lines,
    'Julia/R/Prolog/Tcl require their runtime packages; embedded/CUDA need project/hardware configuration.'
  )
  table.insert(
    lines,
    'See :Debugging for MATLAB, Zsh, AWK, Lisp/Scheme and simulation/config-file limitations.'
  )
  return lines
end

function M.setup_commands()
  vim.api.nvim_create_user_command('DebugInstall', function()
    require('config.tooling').install(M.packages, function()
      M.setup_adapters()
    end)
  end, { desc = 'Install curated debug adapters' })
  vim.api.nvim_create_user_command('DebugInfo', function()
    local lines = M.info_lines()
    vim.cmd.new()
    vim.bo.buftype, vim.bo.bufhidden, vim.bo.swapfile = 'nofile', 'wipe', false
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.bo.modifiable = false
    vim.keymap.set('n', 'q', '<Cmd>close<CR>', { buffer = true, silent = true })
  end, { desc = 'Show debugger availability' })
  vim.api.nvim_create_user_command('Debugging', function()
    vim.cmd.edit(vim.fn.fnameescape(vim.fn.stdpath('config') .. '/DEBUGGING.md'))
  end, { desc = 'Open debugging guide' })
  vim.api.nvim_create_user_command('DebugVim', function(args)
    local file = args.args ~= '' and args.args or vim.api.nvim_buf_get_name(0)
    if args.args == '' and vim.bo.filetype ~= 'vim' then
      vim.notify('Open a Vimscript file or pass its path to :DebugVim.', vim.log.levels.WARN)
      return
    end
    vim.cmd('debug source ' .. vim.fn.fnameescape(file))
  end, { nargs = '?', complete = 'file', desc = 'Source Vimscript in the built-in step debugger' })
  vim.api.nvim_create_user_command('DebugListen', function()
    require('osv').launch({ host = '127.0.0.1', port = 8086 })
  end, { desc = 'Start a Lua debugging server in this Neovim (attach from a second instance)' })
end

function M.setup()
  M.setup_adapters()
  M.setup_configurations()
  M.setup_project_configs()
  M.setup_commands()
end

return M
