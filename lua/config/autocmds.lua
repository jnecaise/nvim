vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.highlight.on_yank()
  end,
  group = vim.api.nvim_create_augroup('YankHighlight', { clear = true }),
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspAttach', { clear = true }),
  callback = function(args)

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

    vim.keymap.set('n', '<Leader>e', vim.diagnostic.open_float,
      { buffer = args.buf, desc = 'LSP: [e]rror float', silent = true })
    vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1 }) end,
      { buffer = args.buf, desc = 'LSP: Next Diagnostic', silent = true })
    vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end,
      { buffer = args.buf, desc = 'LSP: Prev Diagnostic', silent = true })

    vim.keymap.set('n', '<Leader>cl', function()
      local filter = { bufnr = args.buf }
      vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled(filter), filter)
    end, { buffer = args.buf, desc = 'LSP: Toggle [c]ode [l]ens', silent = true })

    vim.keymap.set('n', '<Leader>ih', function()
      local filter = { bufnr = args.buf }
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
    end, { buffer = args.buf, desc = 'LSP: Toggle [i]nlay [h]ints', silent = true })
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'qf',
  callback = function()
    vim.keymap.set('n', '<Esc>', function()
      if vim.fn.getwininfo(vim.api.nvim_get_current_win())[1].loclist == 1 then
        vim.cmd.lclose()
      else
        vim.cmd.cclose()
      end
    end, { buffer = true, desc = 'Close list window', silent = true })
  end,
})

