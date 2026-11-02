return {
  {
    'stevearc/conform.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    cmd = { 'ConformInfo' },
    config = function()
      local conform = require('conform')
      local languages = require('config.languages')
      local by_ft = {}
      for ft, formatters in pairs(languages.formatters) do
        local selected, filetype = formatters, ft
        by_ft[ft] = function(bufnr)
          -- fprettify is for free-form Fortran, not legacy fixed-form source.
          local ext = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ':e'):lower()
          if filetype == 'fortran' and vim.tbl_contains({ 'f', 'for', 'f77' }, ext) then
            return {}
          end
          return vim.tbl_filter(function(name)
            return conform.get_formatter_info(name, bufnr).available
          end, selected)
        end
      end
      conform.setup({
        formatters_by_ft = by_ft,
        notify_no_formatters = false,
        default_format_opts = { lsp_format = 'fallback' },
        format_on_save = function(bufnr)
          if
            vim.g.autoformat == false
            or vim.b[bufnr].autoformat == false
            or vim.bo[bufnr].buftype ~= ''
            or not vim.bo[bufnr].modifiable
            or vim.api.nvim_buf_get_offset(bufnr, vim.api.nvim_buf_line_count(bufnr))
              > 2 * 1024 * 1024
          then
            return
          end
          return require('config.tooling').format_options(bufnr)
        end,
        formatters = {
          shfmt_zsh = {
            inherit = 'shfmt',
            prepend_args = { '-ln', 'zsh' },
          },
        },
      })
    end,
  },
  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function()
      local lint = require('lint')
      lint.linters_by_ft = require('config.languages').linters
      -- Preserve project yamllint configuration; otherwise match Prettier's defaults.
      local yaml_linter = vim.deepcopy(lint.linters.yamllint)
      lint.linters.yamllint = function()
        local definition = vim.deepcopy(yaml_linter)
        local path = vim.api.nvim_buf_get_name(0)
        if not vim.fs.root(path, { '.yamllint', '.yamllint.yaml', '.yamllint.yml' }) then
          definition.args = {
            '--format',
            'parsable',
            '-d',
            '{extends: default, rules: {document-start: disable, line-length: disable}}',
            '-',
          }
        end
        return definition
      end
      -- Stylelint needs project rules. Other linters have useful standalone defaults.
      local stylelint_configs = {
        'stylelint.config.js',
        'stylelint.config.cjs',
        'stylelint.config.mjs',
        'stylelint.config.ts',
        '.stylelintrc',
        '.stylelintrc.json',
        '.stylelintrc.yaml',
        '.stylelintrc.yml',
        '.stylelintrc.js',
        '.stylelintrc.cjs',
      }
      local function run(bufnr)
        if
          not vim.api.nvim_buf_is_valid(bufnr)
          or vim.bo[bufnr].buftype ~= ''
          or not vim.bo[bufnr].modifiable
          or vim.api.nvim_buf_get_name(bufnr) == ''
        then
          return
        end
        vim.api.nvim_buf_call(bufnr, function()
          local ft = vim.bo[bufnr].filetype
          local names = lint.linters_by_ft[ft] or lint.linters_by_ft[ft:match('^[^.]+')] or {}
          local available = {}
          local dirname = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
          for _, name in ipairs(names) do
            local definition = lint.linters[name]
            if type(definition) == 'function' then
              definition = definition()
            end
            local command = type(definition.cmd) == 'function' and definition.cmd()
              or definition.cmd
            local configured = name ~= 'stylelint' or vim.fs.root(dirname, stylelint_configs) ~= nil
            if configured and vim.fn.executable(command) == 1 then
              table.insert(available, name)
            end
          end
          if #available > 0 then
            lint.try_lint(available, { cwd = dirname })
          end
        end)
      end
      local group = vim.api.nvim_create_augroup('UserLint', { clear = true })
      vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
        group = group,
        callback = function(args)
          run(args.buf)
        end,
      })
      vim.api.nvim_create_user_command('Lint', function()
        run(vim.api.nvim_get_current_buf())
      end, { desc = 'Run available linters for this buffer' })
      vim.keymap.set('n', '<Leader>cL', '<Cmd>Lint<CR>', { desc = '[C]ode [L]int' })
    end,
  },
}
