local M = {}
local languages = require('config.languages')

local function executable(command)
  return command and vim.fn.executable(command) == 1
end

function M.jdk_home(minimum)
  minimum = minimum or 21
  local homes = { vim.env.JDTLS_JAVA_HOME or '', vim.env.JAVA_HOME or '' }
  vim.list_extend(
    homes,
    vim.fn.glob('/Library/Java/JavaVirtualMachines/*/Contents/Home', false, true)
  )
  vim.list_extend(
    homes,
    vim.fn.glob('/opt/homebrew/opt/openjdk*/libexec/openjdk.jdk/Contents/Home', false, true)
  )
  -- Kotlin LS bundles a current JetBrains runtime which can also host JDT LS.
  local mason = require('mason.settings').current.install_root_dir
  vim.list_extend(
    homes,
    vim.fn.glob(mason .. '/packages/kotlin-lsp/*/jbr/Contents/Home', false, true)
  )
  vim.list_extend(homes, vim.fn.glob(mason .. '/packages/kotlin-lsp/*/jbr', false, true))
  for _, home in ipairs(homes) do
    if
      home ~= ''
      and executable(home .. '/bin/java')
      and vim.fn.filereadable(home .. '/release') == 1
    then
      local release = table.concat(vim.fn.readfile(home .. '/release'), '\n')
      local major = tonumber(release:match('JAVA_VERSION="(%d+)')) or 0
      if major >= minimum then
        return home
      end
    end
  end
end

function M.missing(requirements)
  local missing = {}
  for _, command in ipairs(requirements or {}) do
    if command == 'jdk' or command == 'jdk25' then
      local minimum = command == 'jdk25' and 25 or 21
      if not M.jdk_home(minimum) then
        table.insert(missing, 'Java ' .. minimum .. '+ runtime (JAVA_HOME / JDTLS_JAVA_HOME)')
      end
    elseif not executable(command) then
      table.insert(missing, command)
    end
  end
  return missing
end

function M.enable_servers()
  if executable('vscode-eslint-language-server') then
    vim.lsp.enable('eslint')
  end
  for name, spec in pairs(languages.servers) do
    if executable(spec.command) and #M.missing(spec.requires) == 0 then
      vim.lsp.enable(name)
    end
  end
end

function M.setup_lsp()
  if
    vim.fn.isdirectory('/Library/TeX/texbin') == 1
    and not vim.env.PATH:find('/Library/TeX/texbin', 1, true)
  then
    vim.env.PATH = vim.env.PATH .. ':/Library/TeX/texbin'
  end
  -- Xcode supplies sourcekit-lsp outside the usual PATH.
  if not executable('sourcekit-lsp') then
    local sourcekit =
      '/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/sourcekit-lsp'
    if executable(sourcekit) then
      languages.servers.sourcekit.command = sourcekit
      languages.servers.sourcekit.config.cmd = { sourcekit }
    end
  end
  local jdk = M.jdk_home()
  if jdk then
    vim.env.JAVA_HOME = jdk
  end
  vim.lsp.config('*', { capabilities = require('cmp_nvim_lsp').default_capabilities() })
  for name, spec in pairs(languages.servers) do
    local opts = vim.deepcopy(spec.config or {})
    -- Mason provides launcher details for Julia, R and native COBOL.
    local ok, extension = pcall(require, 'mason-lspconfig.lsp.' .. name)
    if ok then
      opts = vim.tbl_deep_extend('force', extension, opts)
    end
    if name == 'matlab_ls' then
      local install = vim.env.MATLAB_ROOT
        or vim.fn.glob('/Applications/MATLAB*.app', false, true)[1]
        or ''
      opts.settings = {
        MATLAB = {
          installPath = install,
          indexWorkspace = true,
          matlabConnectionTiming = install == '' and 'never' or 'onDemand',
        },
      }
    elseif name == 'jdtls' then
      -- java-debug runs inside JDT LS; the bundle must be present at LSP startup.
      local debug_bundle = require('mason.settings').current.install_root_dir
        .. '/share/java-debug-adapter/com.microsoft.java.debug.plugin.jar'
      opts.init_options = { bundles = vim.fn.filereadable(debug_bundle) == 1 and { debug_bundle } or {} }
      -- Hash the complete root to avoid collisions between projects with the same name.
      opts.cmd = function(dispatchers, config)
        local root = config.root_dir or vim.fn.getcwd()
        local workspace = vim.fn.stdpath('cache') .. '/jdtls/' .. vim.fn.sha256(root):sub(1, 16)
        local install = require('mason-registry').get_package('jdtls'):get_install_path()
        local system = vim.uv.os_uname()
        local platform = system.sysname == 'Darwin' and 'mac'
          or (system.sysname == 'Linux' and 'linux' or 'win')
        local arm = system.machine == 'arm64' or system.machine == 'aarch64'
        local shared = install .. '/config_' .. platform .. (arm and '_arm' or '')
        if vim.fn.isdirectory(shared) == 0 then
          shared = install .. '/config_' .. platform
        end
        local java = assert(M.jdk_home(25), 'JDT LS requires a Java 25+ runtime') .. '/bin/java'
        return vim.lsp.rpc.start({
          'jdtls',
          '--java-executable',
          java,
          '--jvm-arg=-Dosgi.sharedConfiguration.area=' .. shared,
          '-configuration',
          workspace .. '/configuration',
          '-data',
          workspace .. '/workspace',
        }, dispatchers, { cwd = config.cmd_cwd, env = config.cmd_env })
      end
    end
    vim.lsp.config(name, opts)
  end
  -- ESLint is a lint/code-action server alongside vtsls, only in configured projects.
  vim.lsp.config('eslint', {
    settings = { format = false, workingDirectory = { mode = 'auto' } },
    root_dir = function(bufnr, on_dir)
      local root = vim.fs.root(bufnr, {
        'eslint.config.js',
        'eslint.config.mjs',
        'eslint.config.cjs',
        'eslint.config.ts',
        'eslint.config.mts',
        'eslint.config.cts',
        '.eslintrc',
        '.eslintrc.json',
        '.eslintrc.js',
        '.eslintrc.cjs',
        '.eslintrc.yml',
        '.eslintrc.yaml',
      })
      if root then
        on_dir(root)
      end
    end,
  })
  M.enable_servers()
  local group = vim.api.nvim_create_augroup('UserLanguageTools', { clear = true })
  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    callback = function()
      M.enable_servers()
      if executable('vscode-eslint-language-server') then
        vim.lsp.enable('eslint')
      end
    end,
  })
  require('mason-registry'):on('package:install:success', vim.schedule_wrap(M.enable_servers))
end

function M.format_options(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr, method = 'textDocument/formatting' })
  table.sort(clients, function(a, b)
    return a.name < b.name
  end)
  local id = clients[1] and clients[1].id
  return {
    bufnr = bufnr,
    timeout_ms = 2000,
    lsp_format = 'fallback',
    filter = function(client)
      return client.id == id
    end,
  }
end

function M.format()
  require('conform').format(M.format_options())
end

function M.toggle_format()
  vim.b.autoformat = not (vim.g.autoformat ~= false and vim.b.autoformat ~= false)
  vim.notify('Format on save: ' .. (vim.b.autoformat and 'on' or 'off'))
end

function M.packages()
  local unique = {}
  for _, spec in pairs(languages.servers) do
    if spec.package then
      unique[spec.package] = true
    end
  end
  for _, name in ipairs(languages.extra_packages) do
    unique[name] = true
  end
  return vim.fn.sort(vim.tbl_keys(unique))
end

-- Explicit installation keeps startup predictable, including on offline machines.
function M.install(names, done)
  names = names and #names > 0 and names or M.packages()
  local registry = require('mason-registry')
  registry.refresh(function()
    vim.schedule(function()
      local results, pending = {}, #names
      local function finish(name, status)
        results[name] = status
        pending = pending - 1
        if pending == 0 then
          M.enable_servers()
          vim.notify('Language tool installation finished. See :Mason and :ToolingInfo.')
          if done then
            done(results)
          end
        end
      end
      for _, name in ipairs(names) do
        local missing = M.missing(languages.package_requires[name])
        if #missing > 0 then
          finish(name, 'requires ' .. table.concat(missing, ', '))
        else
          local ok, pkg = pcall(registry.get_package, name)
          if not ok then
            finish(name, 'not available in Mason registry')
          elseif pkg:is_installing() then
            finish(name, 'already installing; see :Mason')
          elseif pkg:is_installed() then
            finish(name, 'installed')
          else
            pkg:install(
              {},
              vim.schedule_wrap(function(success, err)
                finish(name, success and 'installed' or ('failed: ' .. tostring(err)))
              end)
            )
          end
        end
      end
    end)
  end)
end

function M.info_lines()
  local lines = {
    'Language tooling',
    '',
    'Install supported tools: :ToolingInstall (or :ToolingInstall package-name ...)',
    'Current buffer: :ConformInfo / :LspInfo | Full guide: :LanguageSupport',
    '',
    'Server availability (ready means executable found, not a live-session test):',
  }
  for _, name in ipairs(vim.fn.sort(vim.tbl_keys(languages.servers))) do
    local spec = languages.servers[name]
    local missing = M.missing(spec.requires)
    if not executable(spec.command) then
      table.insert(missing, spec.command)
    end
    table.insert(
      lines,
      string.format(
        '  %-26s %s',
        name,
        #missing == 0 and 'ready' or ('missing: ' .. table.concat(missing, ', '))
      )
    )
  end
  table.insert(lines, '')
  table.insert(lines, 'Extra tools:')
  local registry = require('mason-registry')
  for _, name in ipairs(languages.extra_packages) do
    local ok, pkg = pcall(registry.get_package, name)
    local status = ok and pkg:is_installed() and 'installed' or 'not installed by Mason'
    local missing = M.missing(languages.package_requires[name])
    if #missing > 0 then
      status = status .. '; requires ' .. table.concat(missing, ', ')
    end
    table.insert(lines, '  ' .. name .. ': ' .. status)
  end
  table.insert(lines, '')
  table.insert(
    lines,
    'Project/runtime requirements and unsupported categories are listed in :LanguageSupport.'
  )
  return lines
end

function M.setup_commands()
  vim.api.nvim_create_user_command('ToolingInstall', function(args)
    M.install(args.fargs)
  end, {
    nargs = '*',
    complete = function()
      return M.packages()
    end,
    desc = 'Install curated language tools',
  })
  vim.api.nvim_create_user_command('ToolingInfo', function()
    local lines = M.info_lines()
    vim.cmd.new()
    vim.bo.buftype = 'nofile'
    vim.bo.bufhidden = 'wipe'
    vim.bo.swapfile = false
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.bo.modifiable = false
    vim.keymap.set('n', 'q', '<Cmd>close<CR>', { buffer = true, silent = true })
  end, { desc = 'Show language tool availability' })
  vim.api.nvim_create_user_command('LanguageSupport', function()
    vim.cmd.edit(vim.fn.fnameescape(vim.fn.stdpath('config') .. '/LANGUAGE_SUPPORT.md'))
  end, { desc = 'Open language support guide' })
  vim.api.nvim_create_user_command('Format', M.format, { desc = 'Format current buffer' })
  vim.keymap.set({ 'n', 'x' }, '<Leader>cf', M.format, { desc = '[C]ode [F]ormat' })
  vim.keymap.set('n', '<Leader>tf', M.toggle_format, { desc = '[T]oggle buffer [F]ormat on save' })
  vim.keymap.set('n', '<Leader>ct', '<Cmd>ToolingInfo<CR>', { desc = '[C]ode [T]ool status' })
end

return M
