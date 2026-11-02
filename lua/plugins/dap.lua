return {
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      { 'nvim-neotest/nvim-nio' },
      { 'rcarriga/nvim-dap-ui' },
      { 'mfussenegger/nvim-jdtls' },
      { 'jbyuki/one-small-step-for-vimkind' },
    },

    config = function()
      local dap = require('dap')
      local dapui = require('dapui')
      local widgets = require('dap.ui.widgets')

      dapui.setup()
      require('config.debugging').setup()

      dap.listeners.after.event_initialized['dapui_config'] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated['dapui_config'] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited['dapui_config'] = function()
        dapui.close()
      end
      dap.set_log_level('WARN')

      vim.keymap.set('n', '<F5>', dap.continue, { desc = 'Debug: Start/Continue' })
      vim.keymap.set('n', '<Leader>du', dapui.toggle, { desc = 'Debug: Toggle UI' })
      vim.keymap.set('n', '<Leader>de', function()
        dapui.eval()
      end, { desc = 'Debug: Evaluate expression' })
      vim.keymap.set('n', '<Leader>dP', dap.pause, { desc = 'Debug: Pause' })
      vim.keymap.set('n', '<Leader>di', '<Cmd>DebugInfo<CR>', { desc = 'Debug: Adapter status' })
      vim.keymap.set('n', '<Leader>dc', dap.run_to_cursor, { desc = 'Debug: Run to cursor' })
      vim.keymap.set(
        'n',
        '<Leader>dC',
        dap.clear_breakpoints,
        { desc = 'Debug: Clear breakpoints' }
      )
      vim.keymap.set('n', '<F6>', dap.terminate, { desc = 'Debug: Stop' })
      vim.keymap.set('n', '<F10>', dap.step_over, { desc = 'Debug: Step Over' })
      vim.keymap.set('n', '<F11>', dap.step_into, { desc = 'Debug: Step Into' })
      vim.keymap.set('n', '<F12>', dap.step_out, { desc = 'Debug: Step Out' })
      vim.keymap.set('n', '<Leader>b', dap.toggle_breakpoint, { desc = 'Debug: Toggle Breakpoint' })
      vim.keymap.set(
        'n',
        '<Leader>cb',
        dap.toggle_breakpoint,
        { desc = 'Debug: Toggle Breakpoint' }
      )
      vim.keymap.set('n', '<Leader>B', function()
        require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: '))
      end, { desc = 'Set Conditional Breakpoint' })
      vim.keymap.set('n', '<Leader>lp', function()
        require('dap').set_breakpoint(nil, nil, vim.fn.input('Log point message: '))
      end, { desc = 'Debug: Set Log Point' })
      vim.keymap.set('n', '<Leader>dr', dap.repl.open, { desc = 'Debug: Open REPL' })
      vim.keymap.set('n', '<Leader>dl', dap.run_last, { desc = 'Debug: Run Last' })
      vim.keymap.set({ 'n', 'v' }, '<Leader>dh', widgets.hover, { desc = 'Debug: Hover' })
      vim.keymap.set({ 'n', 'v' }, '<Leader>dp', widgets.preview, { desc = 'Debug: Preview' })
      vim.keymap.set('n', '<Leader>df', function()
        widgets.centered_float(widgets.frames)
      end)
      vim.keymap.set('n', '<Leader>ds', function()
        widgets.centered_float(widgets.scopes)
      end)
    end,
  },
}
