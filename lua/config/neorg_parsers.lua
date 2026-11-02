local M = {}
local grammars = {
  { lang = 'norg', repo = 'tree-sitter-norg', revision = 'aa1a1a7ded81a094cc3d5cb14bea6f34b86d8688', scanner = true },
  { lang = 'norg_meta', repo = 'tree-sitter-norg-meta', revision = '6f0510cc516a3af3396a682fbd6655486c2c9d2d' },
}

-- These pinned grammars predate the current tree-sitter CLI build format.
-- Compile their generated sources directly, including Norg's C++ scanner.
function M.install(opts)
  opts = opts or {}
  local temporary = vim.fn.tempname()
  vim.fn.mkdir(temporary, 'p')
  local function run(command, cwd)
    local result = vim.system(command, { cwd = cwd, text = true }):wait(120000)
    assert(result.code == 0, table.concat(command, ' ') .. '\n' .. (result.stderr or ''))
  end
  local ok, err = xpcall(function()
    local destination = opts.install_dir or (vim.fn.stdpath('data') .. '/site/parser')
    vim.fn.mkdir(destination, 'p')
    for _, grammar in ipairs(grammars) do
      local source = opts.source_root and (opts.source_root .. '/' .. grammar.repo) or (temporary .. '/' .. grammar.repo)
      if not opts.source_root then
        run({ 'git', 'clone', '--quiet', 'https://github.com/nvim-neorg/' .. grammar.repo .. '.git', source })
        run({ 'git', 'checkout', '--quiet', grammar.revision }, source)
      end
      local object = temporary .. '/' .. grammar.lang .. '.o'
      run({ 'cc', '-O2', '-fPIC', '-I', source .. '/src', '-c', source .. '/src/parser.c', '-o', object })
      local output = temporary .. '/' .. grammar.lang .. '.so'
      local link = { 'c++', '-shared', '-fPIC', object, '-o', output }
      if grammar.scanner then
        local scanner = temporary .. '/scanner.o'
        run({ 'c++', '-std=c++14', '-O2', '-fPIC', '-I', source .. '/src', '-c', source .. '/src/scanner.cc', '-o', scanner })
        table.insert(link, scanner)
      end
      run(link)
      assert(vim.uv.fs_copyfile(output, destination .. '/' .. grammar.lang .. '.so'))
    end
  end, debug.traceback)
  vim.fn.delete(temporary, 'rf')
  if not ok then error(err) end
  vim.notify('Neorg parsers installed. Restart Neovim to use updated parsers.')
end

return M
