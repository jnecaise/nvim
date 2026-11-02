return {
  {
    'mason-org/mason.nvim',
    opts = {
      max_concurrent_installers = 4,
      ui = {
        border = 'rounded',
        icons = { package_installed = '✓', package_pending = '➜', package_uninstalled = '✗' },
      },
    },
  },
  {
    'mason-org/mason-lspconfig.nvim',
    dependencies = {
      'mason-org/mason.nvim',
      'neovim/nvim-lspconfig',
      'hrsh7th/cmp-nvim-lsp',
    },
    config = function()
      -- Explicit selection avoids accidentally starting competing servers.
      require('mason-lspconfig').setup({ automatic_enable = false })
      require('config.tooling').setup_lsp()
      require('config.tooling').setup_commands()
    end,
  },
}
