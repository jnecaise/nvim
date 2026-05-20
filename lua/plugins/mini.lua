return {
  {
    'nvim-mini/mini.nvim',
    version = false,
    config = function()
      require('mini.diff').setup()
      require('mini.icons').setup()
      -- require('mini.pairs').setup()
      require('mini.files').setup({
        vim.keymap.set('n', '<M-m>', '<Cmd>lua MiniFiles.open()<CR>',
          { silent = true, desc = '[M-m] Open MiniFiles Browser' })
      })

      MiniIcons.mock_nvim_web_devicons()
    end,
  }
}
