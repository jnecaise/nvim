vim.keymap.set({ 'n', 'v' }, '<Space>', '<NOP>', { silent = true })

vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

if vim.env.TMUX == nil then
  vim.keymap.set('n', '<C-h>', '<C-w>h')
  vim.keymap.set('n', '<C-j>', '<C-w>j')
  vim.keymap.set('n', '<C-k>', '<C-w>k')
  vim.keymap.set('n', '<C-l>', '<C-w>l')
else
  vim.keymap.set('n', '<C-h>', '<Cmd>TmuxNavigateLeft<CR>', {})
  vim.keymap.set('n', '<C-j>', '<Cmd>TmuxNavigateDown<CR>', {})
  vim.keymap.set('n', '<C-k>', '<Cmd>TmuxNavigateUp<CR>', {})
  vim.keymap.set('n', '<C-l>', '<Cmd>TmuxNavigateRight<CR>', {})
end

vim.keymap.set('n', '<Leader>o', 'm`o<Esc>``', { desc = 'Insert empty line below the current line', silent = true })
vim.keymap.set('n', '<Leader>O', 'm`O<Esc>``', { desc = 'Insert empty line above the current line', silent = true })

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal insert mode' })

vim.keymap.set('n', '<M-K>', '<Cmd>Man<CR>', { desc = 'Display Man page of item under cursor', silent = true })

vim.keymap.set('n', '<Leader>tw', ':set wrap!<CR>', { desc = '[T]oggle line [W]rap' })

vim.keymap.set('n', '<S-l>', ':bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<S-h>', ':bprevious<CR>', { desc = 'Previous buffer' })
