return {
  {
    'nvim-telescope/telescope.nvim',
    version = '*',
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    config = function()
      require('telescope').setup({
        defaults = {
          mappings = {
            i = {
              ['<C-u>'] = false,
              ['<C-d>'] = false,
            },
          },
          file_ignore_patterns = { 'node_modules/', '%.git/', 'target/', '%.o$', '%.out$' },
        },
      })
      local builtin = require('telescope.builtin')

      vim.keymap.set('n', '<Leader>gf', builtin.git_files, { desc = 'Search [g]it [f]iles' })
      vim.keymap.set('n', '<Leader>ff', builtin.find_files, { desc = '[f]ind [f]iles' })
      vim.keymap.set('n', '<Leader>fb', builtin.buffers, { desc = '[f]ind [b]uffers' })
      vim.keymap.set('n', '<Leader>fh', builtin.help_tags, { desc = '[f]ind [h]elp' })
      vim.keymap.set('n', '<Leader>fw', builtin.grep_string, { desc = '[f]ind current [w]ord' })
      vim.keymap.set('n', '<Leader>fg', builtin.live_grep, { desc = '[f]ind by [g]rep' })
      vim.keymap.set('n', '<Leader>fd', builtin.diagnostics, { desc = '[f]ind [d]iagnostic' })
      vim.keymap.set('n', '<Leader>?', builtin.oldfiles, { desc = '[?] Find recently opened files' })
      vim.keymap.set('n', '<Leader><Space>', builtin.buffers, { desc = '[ ] Find existing buffer' })
      vim.keymap.set('n', '<Leader>/', builtin.current_buffer_fuzzy_find, 
        { desc = '[/] Fuzzily search in current buffer' })
      vim.keymap.set('n', '<Leader>fx', builtin.keymaps, { desc = '[f]ind [k]eymaps' })
      vim.keymap.set('n', '<Leader>fr', builtin.lsp_references, { desc = '[f]ind [r]eferences' })
    end,
  },

  {
    'nvim-telescope/telescope-fzf-native.nvim',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    cond = function()
      return vim.fn.executable('cmake') == 1
    end,
    build = 'cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release --target install',
    config = function()
      require('telescope').load_extension('fzf')
    end,
  },

  {
    'nvim-telescope/telescope-ui-select.nvim',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    config = function()
      require('telescope').setup({
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown({}),
          },
        },
      })
      require('telescope').load_extension('ui-select')
    end,
  },
}
