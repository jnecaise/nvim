return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').setup({})

      local function register_flatbuffers()
        require('nvim-treesitter.parsers').flatbuffers = {
          install_info = {
            url = 'https://github.com/smpanaro/tree-sitter-flatbuffers',
            queries = 'queries',
          },
        }
      end
      register_flatbuffers()
      local group = vim.api.nvim_create_augroup('UserTreesitter', { clear = true })
      vim.api.nvim_create_autocmd('User', {
        group = group,
        pattern = 'TSUpdate',
        callback = register_flatbuffers,
      })
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        callback = function(args)
          if vim.bo[args.buf].buftype ~= '' then
            return
          end
          -- Keep normal syntax/indentation when a parser is not installed.
          if pcall(vim.treesitter.start, args.buf) then
            local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
            if lang and vim.treesitter.query.get(lang, 'indents') then
              -- Apply after the built-in indent scripts for this filetype.
              local filetype = vim.bo[args.buf].filetype
              vim.schedule(function()
                if vim.api.nvim_buf_is_valid(args.buf) and vim.bo[args.buf].filetype == filetype then
                  vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
              end)
            end
          end
        end,
      })
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    opts = {},
  },
}
