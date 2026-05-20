return {
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',

    config = function()
      require('nvim-treesitter').setup({
        highlight = { enable = true },
        indent = { enable = true },
        auto_install = true
      })
    end
  },
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    opts = {}
  }
}
