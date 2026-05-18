return {
  {
    'mason-org/mason.nvim',
    opts = {
      ui = {
        border = 'rounded',
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗"
        }
      }
    }
  },

  {
    'mason-org/mason-lspconfig.nvim',
    opts = {
      handlers = {
        function(server_name)
          require('lspconfig')[server_name].setup({})
        end,
        clangd = function()
          require('lspconfig').clangd.setup({
            cmd = {
              'clangd',
              '--experimental-modules-support',
            },
          })
        end,
      }
    }
  },

  {
    'jay-babu/mason-nvim-dap.nvim',
    opts = {}
  },

  {
    'jay-babu/mason-null-ls.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {},
  }
}
