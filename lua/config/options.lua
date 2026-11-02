vim.o.colorcolumn = "80"
vim.o.expandtab = true
vim.o.scrolloff = 5
vim.o.shiftwidth = 2
vim.o.smartindent = true
vim.o.softtabstop = 2
vim.o.tabstop = 2
vim.o.wrap = true

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.hlsearch = false
vim.o.incsearch = true

vim.o.number = true
vim.o.relativenumber = true
vim.wo.signcolumn = "yes"
vim.o.mouse = "a"
vim.o.clipboard = "unnamedplus"
vim.o.breakindent = true
vim.o.timeout = true
vim.o.timeoutlen = 300
vim.o.completeopt = "menuone,noselect,noinsert,preview"
vim.o.splitright = true
vim.o.termguicolors = true
vim.o.background = "dark"
vim.o.winborder = "single"

vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldenable = false
vim.o.foldlevel = 99

vim.o.matchtime = 3
vim.o.showmatch = true
vim.o.undofile = true

vim.filetype.add({
  extension = {
    fbs = 'flatbuffers',
  },
})

vim.treesitter.language.register('flatbuffers', { 'fbs' })

vim.filetype.add({
  extension = { sls = 'scheme', cu = 'cuda', cuh = 'cuda', fbs = 'flatbuffers' },
  filename = { Containerfile = 'dockerfile', ['.tmux.conf'] = 'tmux' },
  pattern = {
    ['.*Containerfile%..*'] = 'dockerfile',
    ['.*/compose%.ya?ml'] = 'yaml.docker-compose',
    ['.*/compose%..*%.ya?ml'] = 'yaml.docker-compose',
    ['.*/docker%-compose%.ya?ml'] = 'yaml.docker-compose',
    ['.*/docker%-compose%..*%.ya?ml'] = 'yaml.docker-compose',
    ['.*/%.github/workflows/.*%.ya?ml'] = 'yaml.ghaction',
    ['.*/roles/[^/]+/tasks/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/roles/[^/]+/handlers/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/playbooks/.*%.ya?ml'] = 'yaml.ansible',
  },
})
