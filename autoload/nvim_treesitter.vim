" Neorg 9 uses this legacy entry point for indentation inside code blocks.
" Delegate to the current nvim-treesitter API.
function! nvim_treesitter#indent() abort
  return v:lua.require('nvim-treesitter').indentexpr()
endfunction
