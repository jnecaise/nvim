vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.highlight.on_yank()
  end,
  group = vim.api.nvim_create_augroup('YankHighlight', { clear = true }),
})

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local cl_enable = vim.lsp.codelens.is_enabled()
    local ih_enable = vim.lsp.inlay_hint.is_enabled()

    vim.keymap.set('n', 'gd', vim.lsp.buf.definition,
      { buffer = args.buf, desc = 'LSP: [g]oto [d]efinition', silent = true })
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration,
      { buffer = args.buf, desc = 'LSP: [g]oto [D]efinition', silent = true })
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation,
      { buffer = args.buf, desc = 'LSP: [g]oto [i]mplementation', silent = true })
    vim.keymap.set('n', 'gr', vim.lsp.buf.references,
      { buffer = args.buf, desc = 'LSP: [g]oto [r]eference', silent = true })

    vim.keymap.set('n', 'K', vim.lsp.buf.hover,
      { buffer = args.buf, desc = 'LSP: Open Hover', silent = true })

    vim.keymap.set('n', '<Leader>rn', vim.lsp.buf.rename,
      { buffer = args.buf, desc = 'LSP: [r]e[n]ame', silent = true })
    vim.keymap.set({ 'n', 'v' }, '<Leader>ca', vim.lsp.buf.code_action,
      { buffer = args.buf, desc = 'LSP: [c]ode [a]ction', silent = true })

    vim.keymap.set('n', '<Leader>f', vim.lsp.buf.format,
      { buffer = args.buf, desc = 'LSP: [f]ormat buffer', silent = true })

    vim.keymap.set('n', '<Leader>e', vim.diagnostic.open_float,
      { buffer = args.buf, desc = 'LSP: [e]rror float', silent = true })
    vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1 }) end,
      { buffer = args.buf, desc = 'LSP: Next Diagnostic', silent = true })
    vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end,
      { buffer = args.buf, desc = 'LSP: Prev Diagnostic', silent = true })

    vim.keymap.set('n', '<Leader>cl', function()
      if cl_enable then
        vim.lsp.codelens.enable(false)
        cl_enable = false
      else
        vim.lsp.codelens.enable(true)
        cl_enable = true
      end
    end, { buffer = args.buf, desc = 'LSP: Toggle [c]ode [l]ens', silent = true })

    vim.keymap.set('n', '<Leader>ih', function()
      if ih_enable then
        vim.lsp.inlay_hint.enable(false)
        il_enable = false
      else
        vim.lsp.inlay_hint.enable(true)
        ih_enable = true
      end
    end, { buffer = args.buf, desc = 'LSP: Toggle [i]nlay [h]ints', silent = true })
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'qf',
  callback = function()
    vim.keymap.set('n', '<Esc>', '<Cmd>cclose<CR>', { buffer = true, desc = 'Close quickfix window', silent = true })
  end,
})

vim.api.nvim_create_autocmd('User', {
  pattern = 'TSUpdate',
  callback = function()
    require('nvim-treesitter.parsers').flatbuffers = {
      install_info = {
        url = 'https://github.com/smpanaro/tree-sitter-flatbuffers',
        file = { 'src/parser.c' },
        queries = 'queries',
      }
    }
  end
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'flatbuffers',
  callback = function(event)
    vim.treesitter.start(event.buf, 'flatbuffers')
  end,
})
