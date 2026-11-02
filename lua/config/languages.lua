-- One primary server per language. Diagnostics provided by an LSP do not need
-- a second nvim-lint entry for the same tool.
local M = {}

M.servers = {
  clangd = {
    command = 'clangd',
    package = 'clangd',
    config = {
      cmd = { 'clangd', '--background-index', '--clang-tidy', '--experimental-modules-support' },
    },
  },
  basedpyright = {
    command = 'basedpyright-langserver',
    package = 'basedpyright',
    config = {
      settings = { basedpyright = { analysis = { typeCheckingMode = 'standard' } } },
    },
  },
  lua_ls = {
    command = 'lua-language-server',
    package = 'lua-language-server',
    config = {
      cmd = {
        'lua-language-server',
        '--logpath=' .. vim.fn.stdpath('log') .. '/lua_ls',
        '--metapath=' .. vim.fn.stdpath('cache') .. '/lua_ls/meta',
      },
    },
  },
  bashls = { command = 'bash-language-server', package = 'bash-language-server' },
  matlab_ls = { command = 'matlab-language-server', package = 'matlab-language-server' },
  julials = { command = 'julia-lsp', package = 'julia-lsp', requires = { 'julia' } },
  lemminx = { command = 'lemminx', package = 'lemminx' },
  tombi = { command = 'tombi', package = 'tombi' },
  yamlls = {
    command = 'yaml-language-server',
    package = 'yaml-language-server',
    config = {
      -- Ansible has its own primary server; SchemaStore handles Compose YAML.
      filetypes = { 'yaml', 'yaml.ghaction', 'yaml.docker-compose' },
      settings = { yaml = { keyOrdering = false, schemaStore = { enable = true } } },
    },
  },
  jsonls = { command = 'vscode-json-language-server', package = 'json-lsp' },
  vtsls = { command = 'vtsls', package = 'vtsls' },
  html = { command = 'vscode-html-language-server', package = 'html-lsp' },
  jdtls = { command = 'jdtls', package = 'jdtls', requires = { 'jdk25' } },
  fortls = { command = 'fortls', package = 'fortls' },
  marksman = { command = 'marksman', package = 'marksman' },
  texlab = {
    command = 'texlab',
    package = 'texlab',
    config = {
      settings = { texlab = { chktex = { onOpenAndSave = true, onEdit = false } } },
    },
  },
  neocmake = {
    command = 'neocmakelsp',
    package = 'neocmakelsp',
    config = {
      init_options = { format = { enable = true }, lint = { enable = true } },
    },
  },
  rust_analyzer = {
    command = 'rust-analyzer',
    package = 'rust-analyzer',
    requires = { 'cargo' },
    config = {
      settings = { ['rust-analyzer'] = { check = { command = 'clippy' } } },
    },
  },
  asm_lsp = { command = 'asm-lsp', package = 'asm-lsp' },
  vhdl_ls = { command = 'vhdl_ls', package = 'rust_hdl' },
  verible = { command = 'verible-verilog-ls', package = 'verible' },
  tclsp = { command = 'tclsp', package = 'tclint' },
  vimls = { command = 'vim-language-server', package = 'vim-language-server' },
  cssls = { command = 'vscode-css-language-server', package = 'css-lsp' },
  ada_ls = { command = 'ada_language_server', package = 'ada-language-server' },
  arduino_language_server = {
    command = 'arduino-language-server',
    package = 'arduino-language-server',
    requires = { 'arduino-cli', 'clangd' },
  },
  awk_ls = { command = 'awk-language-server', package = 'awk-language-server' },
  dockerls = { command = 'docker-langserver', package = 'dockerfile-language-server' },
  dotls = { command = 'dot-language-server', package = 'dot-language-server' },
  prolog_ls = {
    command = 'prolog-lsp',
    package = 'prolog-lsp',
    requires = { 'swipl' },
    config = {
      cmd = { 'prolog-lsp' },
    },
  },
  kotlin_lsp = { command = 'intellij-server', package = 'kotlin-lsp', requires = { 'jdk' } },
  r_language_server = {
    command = 'r-languageserver',
    package = 'r-languageserver',
    requires = { 'R' },
    config = {
      cmd = { 'r-languageserver' },
    },
  },
  sourcekit = { command = 'sourcekit-lsp', config = { filetypes = { 'swift' } } },
  ansiblels = {
    command = 'ansible-language-server',
    package = 'ansible-language-server',
    config = {
      settings = { ansible = { python = { interpreterPath = 'python3' } } },
    },
  },
  autotools_ls = {
    command = 'autotools-language-server',
    package = 'autotools-language-server',
    config = {
      filetypes = { 'config', 'automake', 'make', 'm4' },
    },
  },
  cobol_ls = { command = 'cobol-language-support', package = 'cobol-language-support' },
  -- These servers are not distributed by Mason. Put their launchers on PATH.
  pasls = { command = 'pasls' },
  scheme_langserver = {
    command = 'scheme-langserver',
    config = {
      cmd = {
        'scheme-langserver',
        vim.fn.stdpath('log') .. '/scheme-langserver.log',
        'enable',
        'disable',
      },
    },
  },
  cl_lsp = {
    command = 'cl-lsp',
    config = {
      cmd = { 'cl-lsp' },
      filetypes = { 'lisp' },
      root_markers = { '.git' },
    },
  },
  tmux_ls = {
    command = 'tmux-language-server',
    config = {
      cmd = { 'tmux-language-server' },
      filetypes = { 'tmux' },
      root_markers = { '.git' },
    },
  },
  flatbuffers_ls = {
    command = 'flatbuffers-language-server',
    config = {
      cmd = { 'flatbuffers-language-server' },
      filetypes = { 'flatbuffers' },
      root_markers = { '.git' },
    },
  },
}

-- A formatter runs once, with LSP formatting used only as a fallback.
M.formatters = {
  c = { 'clang_format' },
  cpp = { 'clang_format' },
  cuda = { 'clang_format' },
  arduino = { 'clang_format' },
  python = { 'ruff_format' },
  lua = { 'stylua' },
  sh = { 'shfmt' },
  bash = { 'shfmt' },
  zsh = { 'shfmt_zsh' },
  matlab = { 'mh_style' },
  xml = { 'xmlformatter' },
  xsd = { 'xmlformatter' },
  svg = { 'xmlformatter' },
  toml = { 'tombi' },
  yaml = { 'prettier' },
  ['yaml.ansible'] = { 'prettier' },
  ['yaml.docker-compose'] = { 'prettier' },
  ['yaml.ghaction'] = { 'prettier' },
  json = { 'prettier' },
  jsonc = { 'prettier' },
  javascript = { 'prettier' },
  javascriptreact = { 'prettier' },
  typescript = { 'prettier' },
  typescriptreact = { 'prettier' },
  html = { 'prettier' },
  css = { 'prettier' },
  scss = { 'prettier' },
  less = { 'prettier' },
  java = { 'google-java-format' },
  fortran = { 'fprettify' },
  markdown = { 'prettier' },
  tex = { 'tex-fmt' },
  plaintex = { 'tex-fmt' },
  bib = { 'bibtex-tidy' },
  cmake = { 'gersemi' },
  rust = { 'rustfmt' },
  vhdl = { 'vsg' },
  verilog = { 'verible' },
  systemverilog = { 'verible' },
  tcl = { 'tclfmt' },
  sdc = { 'tclfmt' },
  xdc = { 'tclfmt' },
  upf = { 'tclfmt' },
  dockerfile = { 'dockerfmt' },
  awk = { 'gawk' },
  r = { 'air' },
  rmd = { 'prettier' },
  swift = { 'swiftformat' },
}

M.linters = {
  python = { 'ruff' },
  matlab = { 'mh_lint' },
  fortran = { 'fortitude' },
  zsh = { 'zsh' },
  yaml = { 'yamllint' },
  ['yaml.ansible'] = {},
  ['yaml.docker-compose'] = { 'yamllint' },
  markdown = { 'markdownlint-cli2' },
  dockerfile = { 'hadolint' },
  html = { 'htmlhint' },
  css = { 'stylelint' },
  scss = { 'stylelint' },
  less = { 'stylelint' },
  make = { 'checkmake' },
  vim = { 'vint' },
  swift = { 'swiftlint' },
}

M.extra_packages = {
  'clang-format',
  'dockerfmt',
  'ruff',
  'stylua',
  'shellcheck',
  'shfmt',
  'miss_hit',
  'xmlformatter',
  'prettier',
  'google-java-format',
  'fprettify',
  'fortitude',
  'markdownlint-cli2',
  'tex-fmt',
  'bibtex-tidy',
  'gersemi',
  'vhdl-style-guide',
  'air',
  'swiftformat',
  'swiftlint',
  'yamllint',
  'hadolint',
  'htmlhint',
  'stylelint',
  'checkmake',
  'vint',
  'ansible-lint',
  'eslint-lsp',
}
-- Installation prerequisites that Mason does not supply itself.
M.package_requires = {
  dockerfmt = { 'go' },
  ['julia-lsp'] = { 'julia' },
  ['r-languageserver'] = { 'R' },
  ['prolog-lsp'] = { 'swipl' },
  jdtls = { 'jdk25' },
  ['google-java-format'] = { 'jdk' },
  ['kotlin-lsp'] = { 'jdk' },
}

return M
