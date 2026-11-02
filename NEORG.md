# Neorg notes

Notes live in `~/Documents/Neorg`. The workspace is named `notes`; its home page is
`index.norg`. Daily journals use `journal/YYYY/MM/DD.norg`.

Restart Neovim after installation, then use:

| Shortcut | Action |
| --- | --- |
| Space n i | Open notes index |
| Space n n | Create a note (enter a name, including optional subdirectories) |
| Space n j | Open today's journal |
| Space n y | Open yesterday's journal |
| Space n t | Open journal index |
| Space n o | Show this note's outline |

Use `:Neorg journal toc update` to rebuild the journal index after adding entries.
Neorg's standard buffer-local bindings use backslash as the local leader.
See `:help neorg`, and `:checkhealth neorg` for help.
Completion uses your existing completion menu and Ctrl-Space. Note buffers enable
spell checking, wrapping, and concealment; the current line remains editable.

Examples:

```norg
* Projects
- ( ) A task
- (x) A completed task
{:$notes/index:}[Back to notes]
```

Neorg is pinned to 9.6.4 with explicit Git dependencies. Its generated grammar
sources are pinned separately. `:NeorgParsers` reinstalls both parsers using Git
and the system C/C++ compilers; restart Neovim afterward. Use this command instead
of `:Neorg sync-parsers`, which targets the old nvim-treesitter installer.
The small `autoload/nvim_treesitter.vim` adapter routes Neorg's code-block
indentation through the current nvim-treesitter API. Other language parsers and
completion sources retain their existing configuration.

To relocate the workspace, set `vim.g.neorg_workspace` before plugins load, or
edit `lua/plugins/neorg.lua`. Neorg does not open the workspace on startup.
