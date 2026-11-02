return {
  -- Neorg's rockspec advertises grammars as plugins; our installer owns them.
  { 'nvim-neorg/tree-sitter-norg', enabled = false },
  { 'nvim-neorg/tree-sitter-norg-meta', enabled = false },
  {
    'nvim-neorg/neorg',
    version = '9.6.4',
    lazy = false,
    -- Dependencies are loaded as ordinary Git plugins.
    dependencies = {
      'nvim-neotest/nvim-nio',
      { 'nvim-neorg/lua-utils.nvim', tag = 'v1.0.2' },
      { 'MunifTanjim/nui.nvim', tag = '0.3.0' },
      { 'pysan3/pathlib.nvim', tag = 'v2.2.3' },
      'nvim-treesitter/nvim-treesitter',
      'hrsh7th/nvim-cmp',
      'folke/which-key.nvim',
    },
    build = function()
      require('config.neorg_parsers').install()
    end,
    keys = {
      { '<leader>ni', '<cmd>Neorg workspace notes<cr>', desc = 'Notes index' },
      { '<leader>nn', '<Plug>(neorg.dirman.new-note)', desc = 'New note' },
      { '<leader>nj', '<cmd>Neorg journal today<cr>', desc = 'Today’s journal' },
      { '<leader>ny', '<cmd>Neorg journal yesterday<cr>', desc = 'Yesterday’s journal' },
      { '<leader>nt', '<cmd>Neorg journal toc open<cr>', desc = 'Journal index' },
      { '<leader>no', '<cmd>Neorg toc<cr>', desc = 'Note outline' },
    },
    config = function()
      local parsers = require('config.neorg_parsers')
      vim.api.nvim_create_user_command('NeorgParsers', parsers.install, {
        desc = 'Install Neorg parsers from their pinned sources',
      })
      require('neorg').setup({
        load = {
          ['core.defaults'] = {},
          ['core.concealer'] = {},
          ['core.completion'] = { config = { engine = 'nvim-cmp' } },
          ['core.dirman'] = {
            config = {
              workspaces = { notes = vim.g.neorg_workspace or vim.fn.expand('~/Documents/Neorg') },
              default_workspace = 'notes',
              index = 'index.norg',
              use_popup = false,
            },
          },
          ['core.journal'] = { config = { workspace = 'notes', journal_folder = 'journal', strategy = 'nested' } },
        },
      })
      require('cmp').setup.filetype('norg', { sources = { { name = 'neorg' }, { name = 'luasnip' } } })
      require('which-key').add({ { '<leader>n', group = 'Notes' } })
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('UserNeorgOptions', { clear = true }),
        pattern = 'norg',
        callback = function()
          vim.opt_local.conceallevel = 2
          vim.opt_local.concealcursor = ''
          vim.opt_local.wrap = true
          vim.opt_local.linebreak = true
          vim.opt_local.spell = true
        end,
      })
    end,
  },
}
