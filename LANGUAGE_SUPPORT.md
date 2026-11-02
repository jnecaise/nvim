# Language support

This configuration chooses one primary LSP per language, Conform for formatting, and nvim-lint for additional checks. LSP diagnostics count as linting/validation where there is no useful separate linter. ESLint is an intentional lint-only companion to the JavaScript/TypeScript server.

## Commands and keys

- `:ToolingInfo` / `<Space>ct`: show executable availability and missing prerequisites.
- `:ToolingInstall`: install the curated Mason packages that have their required runtimes available. Existing installations are kept; this does not update them. `:ToolingInstall ruff stylua` installs selected packages. No bulk installation occurs at startup.
- `:Mason`: inspect installations, errors, and updates.
- `:LanguageSupport`: open this guide.
- `<Space>cf` / `:Format`: format using the selected formatter, or one formatting-capable LSP as a fallback. Visual `<Space>cf` requests range formatting when supported.
- `<Space>tf`: toggle format on save for the current buffer. `vim.g.autoformat = false` disables it globally; `vim.b.autoformat = false` disables it locally.
- `:ConformInfo`: show the active formatter and why a configured formatter is unavailable.
- `:Lint` / `<Space>cL`: run available extra linters. They also run after opening and saving a file. LSP diagnostics update separately.

The old `<Space>f` formatting mapping was removed because it conflicted with the file-search prefix. Existing `<Space>ff`, `<Space>fg`, and other search shortcuts remain.

## Coverage

“LSP” in a formatting or diagnostics column means the selected server supplies that feature; availability can depend on the installed tool version and project configuration. “No default” means no portable tool has been selected, not that no experimental implementation exists.

| Language / format | Primary LSP | Formatter | Linting / validation and requirements |
|---|---|---|---|
| C | clangd | clang-format | clangd + its clang-tidy integration; use compile_commands.json |
| C++ | clangd | clang-format | Same; experimental C++ modules flag retained from your config |
| CUDA | clangd | clang-format | clangd diagnostics; CUDA toolkit and accurate compilation flags required |
| Python | BasedPyright | Ruff | Ruff lint; BasedPyright type checking; uses project/virtualenv configuration |
| Lua | LuaLS + lazydev for Neovim API types | StyLua | LuaLS diagnostics; project .luarc.json can customize globals |
| Bash / POSIX shell | bash-language-server | shfmt | ShellCheck through bash-language-server; no duplicate ShellCheck process |
| Zsh | No Bash LSP attached | shfmt Zsh mode | zsh syntax check; shfmt 3.13+ required, Zsh parser coverage is incomplete |
| MATLAB | MathWorks MATLAB LS | MISS_HIT mh_style | MISS_HIT mh_lint; full LS features require MATLAB and MATLAB_ROOT |
| Julia | LanguageServer.jl via Mason's julia-lsp launcher | LSP | StaticLint through LSP; Julia runtime required |
| XML / XSD / XSL / SVG | LemMinX | xmlformatter for XML/XSD/SVG; LSP fallback otherwise | XML/schema diagnostics through LSP |
| TOML | Tombi | Tombi | Tombi syntax and schema diagnostics |
| YAML | yaml-language-server | Prettier | LSP schemas + yamllint; project yamllint rules take precedence |
| JSON / JSONC | json-language-server | Prettier | LSP syntax/schema diagnostics; use $schema for custom schemas |
| JavaScript / TypeScript / JSX / TSX | vtsls | Prettier | ESLint companion starts only when an ESLint config is found; install ESLint and its plugins in the project |
| HTML | html-language-server | Prettier | HTMLHint |
| Java | Eclipse JDT LS | google-java-format | JDT diagnostics; Java 25+ runtime required to host the current server, Maven/Gradle project config recommended |
| Fortran | fortls | fprettify | Fortitude; fprettify targets modern/free-form Fortran, fixed-form projects need a compatible formatter |
| Markdown | Marksman | Prettier | markdownlint-cli2; respects project configuration |
| LaTeX | Texlab | tex-fmt | ChkTeX via Texlab; TeX distribution supplies chktex/latexmk |
| BibTeX | Texlab | bibtex-tidy | Texlab bibliography diagnostics; ChkTeX is for TeX, not BibTeX |
| CMake | neocmakelsp | gersemi | neocmakelsp internal lint; cmake-language-server is deliberately not enabled |
| Rust | rust-analyzer | rustfmt | Clippy through rust-analyzer; cargo, rustfmt and clippy required |
| x86 / ARM Assembly | asm-lsp | No default | asm-lsp diagnostics via project assembler/compiler; configure .asm-lsp.toml and compilation flags |
| VHDL | VHDL LS (rust_hdl) | VHDL Style Guide (vsg) | LSP diagnostics; use vhdl_ls.toml for libraries and sources |
| Verilog / SystemVerilog | Verible | Verible | Verible LSP syntax/style diagnostics; project-wide elaboration is outside this setup |
| Tcl / SDC / XDC / UPF | tclsp (tclint) | tclfmt | tclint diagnostics via LSP; configure custom command specs for vendor extensions |
| Vimscript | vim-language-server | LSP fallback if supported | Vint; no separate full formatter selected |
| CSS / SCSS / Less | css-language-server | Prettier | LSP validation; Stylelint only when a project config is found |
| Ada | Ada Language Server | LSP | LSP diagnostics; GNAT/GPR project/toolchain may be required for complete analysis |
| Arduino | arduino-language-server | clang-format | clangd-backed diagnostics; arduino-cli, installed board cores and sketch.yaml default_fqbn required |
| AWK | awk-language-server | gawk pretty printer if installed | LSP diagnostics; gawk must be GNU awk, not macOS awk |
| Common Lisp | cl-lsp (manual install) | No separate formatter selected | LSP features vary; SBCL/Roswell setup required; native Lisp indentation remains available |
| Scheme | scheme-langserver (manual install) | LSP fallback if supplied | LSP analysis is dialect-dependent; Chez/R6RS-oriented server |
| Docker / Podman Containerfiles | dockerfile-language-server | dockerfmt, otherwise LSP fallback | Hadolint; no running container daemon needed for Hadolint |
| Compose YAML | yaml-language-server | Prettier | SchemaStore/Compose schema validation + yamllint |
| DOT / Graphviz | dot-language-server | No separate formatter selected | LSP diagnostics; rendering with dot is a separate Graphviz task |
| Doxygen comments / Doxyfiles | Host-language LSP for comments; none for Doxyfiles | Host formatter for comments | No dedicated Doxyfile linter selected; doxygen build warnings remain build-time checks |
| gnuplot | No default | No default | Built-in syntax/indentation; scripts are not executed on save |
| Prolog | SWI-Prolog lsp_server via prolog-lsp | LSP fallback if supplied | SWI-Prolog runtime required; targets SWI, not every Prolog dialect |
| Kotlin | Official JetBrains Kotlin LSP | LSP | LSP diagnostics; currently alpha, JVM Gradle/Maven projects have the strongest support |
| Make | autotools-language-server | No default (preserve recipe tabs) | checkmake; no blanket whitespace conversion |
| Pascal | pasls (manual install) | No default | Free Pascal project/compiler setup required; Delphi-specific formatters are not assumed safe for all Pascal |
| R | R languageserver | Air | lintr through languageserver when installed in R; R runtime and lintr package required |
| Standalone regex | No universal default | No default | Host-language tools validate embedded regex where supported; no dialect-independent rewriting |
| Swift | Xcode SourceKit-LSP | SwiftFormat | SwiftLint + LSP; Xcode toolchain found automatically on this Mac |
| tmux | tmux-language-server (manual install) | LSP fallback if supplied | LSP capabilities vary; configuration is not sourced into a running tmux server on save |
| Ansible | ansible-language-server | Prettier | ansible-lint through LSP; use yaml.ansible filetype and project inventory/config |
| FlatBuffers | smpanaro/flatbuffers-language-server (manual install) | No separate formatter selected | Server provides flatc errors/warnings; existing .fbs detection and custom Tree-sitter parser retained |
| Autotools | autotools-language-server | No default | LSP support for configure.ac/Makefile.am and make; limited semantic analysis |
| COBOL | Eclipse Che4z COBOL LS | LSP fallback if supplied | Server diagnostics; dialect, copybooks and source format need project-specific configuration |
| Modula-2 | No portable default | No default | Native syntax/indentation; ADW/Stony Brook tooling is dialect-specific and is not assumed compatible |

## Why these choices

- **Python:** BasedPyright provides navigation/type analysis; Ruff provides formatting and linting without stacking Black, isort, Flake8 and multiple Python LSPs.
- **CMake:** neocmakelsp is the actively developed Rust server already installed here; gersemi provides more thorough formatting than the server's basic formatter.
- **Web:** vtsls supplies the VS Code TypeScript service; Prettier is the shared formatter. ESLint/Stylelint retain project-defined rule sets rather than imposing global rules.
- **TOML:** Tombi provides schema-aware editing, formatting and linting in one maintained toolkit. Taplo is not enabled alongside it.
- **Kotlin:** the official JetBrains server replaces the older community server in this configuration; its alpha status and JVM focus are explicit tradeoffs.
- **Containers:** the established Dockerfile server works with both Dockerfile and Containerfile syntax; generic YAML schemas cover Compose. No Docker-specific daemon integration is required.
- **Hardware:** VHDL LS handles VHDL semantics; Verible handles Verilog syntax/style. These do not replace simulation, synthesis or elaboration checks.

## Runtimes and tools outside Mason

The installer skips Julia, R and SWI-Prolog packages when their runtimes are missing. It also skips Java tools without a suitable detected Java runtime and skips dockerfmt without Go. Mason supplies editor tools, not complete compilers, language runtimes, board cores or project dependencies.

- Java: the current JDT LS build requires Java 25+ to run, independently of the Java version targeted by your project. JDTLS_JAVA_HOME and JAVA_HOME are honored when compatible. On macOS, installed Homebrew JDKs and /Library/Java/JavaVirtualMachines are detected. As a fallback, the Java 25 runtime bundled with the selected Kotlin server is used for JDT LS. Your Homebrew JDK 21 remains available for project builds. A separate hashed JDT workspace and matching processor configuration are used for each project. If JDT LS is skipped on a fresh install before Kotlin finishes installing, rerun :ToolingInstall jdtls.
- Julia: install Julia, then run :ToolingInstall julia-lsp. The Mason launcher manages its server environment. Instantiate the project's Julia environment separately.
- R: install R, then :ToolingInstall r-languageserver. In R, install.packages("lintr") enables linting. Air formatting is independent of R.
- MATLAB: set MATLAB_ROOT to the MATLAB application/install directory. Without it, MathWorks LS is started without a MATLAB connection; MISS_HIT works independently.
- Arduino: install arduino-cli and the board core, then set default_fqbn in the sketch's sketch.yaml. The Arduino IDE installation alone does not guarantee arduino-cli is on PATH.
- SWI-Prolog: install swipl, then :ToolingInstall prolog-lsp.
- Common Lisp: follow [cl-lsp installation](https://github.com/cxxxr/cl-lsp) and expose cl-lsp on PATH. A Lisp REPL workflow can be added separately.
- Scheme: follow [scheme-langserver installation](https://github.com/ufo5260987423/scheme-langserver) and expose its launcher on PATH. Select the server appropriate to your Scheme dialect if this one does not match.
- Pascal: build/install [pascal-language-server](https://github.com/genericptr/pascal-language-server), expose pasls and configure the Free Pascal source paths.
- tmux: install [tmux-language-server](https://tmux-language-server.readthedocs.io/en/stable/resources/install.html) in an isolated Python environment and expose its launcher on PATH.
- FlatBuffers: install [flatbuffers-language-server](https://github.com/smpanaro/flatbuffers-language-server) and expose the binary on PATH. :TSInstall flatbuffers installs highlighting separately.
- AWK: GNU gawk is needed for formatting. The macOS awk binary is deliberately not used as a GNU pretty printer.
- Rust: rustup component add rustfmt clippy if those components are missing.
- LaTeX: expose your TeX distribution's bin directory on PATH (on this Mac, /Library/TeX/texbin).

Restart Neovim after adding external runtimes/launchers; newly installed Mason servers are also detected on FileType and package-install events.

Project files such as .clang-format, pyproject.toml, .prettierrc, .stylua.toml, .gersemirc, .yamllint, vhdl_ls.toml and ESLint/Stylelint configs remain authoritative. For standalone files with ambiguous extensions (.m, .pl, .mod, .v), use :setfiletype or a project-specific filetype rule instead of globally forcing one language.

## Validation and this machine

At setup time, 59 selected Mason packages were present. The installer skipped julia-lsp (Julia missing), r-languageserver (R missing), prolog-lsp (SWI-Prolog missing), and dockerfmt (Go missing). Common Lisp, Scheme, Pascal, tmux and FlatBuffers launchers were configured but were not on PATH. Arduino also needs arduino-cli/board configuration, and full MATLAB analysis needs MATLAB. GNU gawk is not installed. Use :ToolingInfo for current availability rather than treating this snapshot as a permanent status.

Validation executed 24 formatter cases, including a second pass to check idempotence; Ruff, Zsh, YAML and Markdown diagnostic publication; and live initialization/attachment of 27 servers (C/C++, Python, Lua, Bash, CMake, TOML, JSON, YAML, JS/TS, HTML, CSS, Fortran, XML, Markdown, TeX, VHDL, Verilog, Tcl, Vimscript, Dockerfile, DOT, MATLAB without a MATLAB connection, Ada, COBOL, Java, Swift and Kotlin). Startup checks do not establish correct project-specific compilers, copybook paths, board cores, schemas, lint rules or every server feature.

## Sources

Selections were checked against the installed nvim-lspconfig/Mason definitions and upstream documentation: [Conform](https://github.com/stevearc/conform.nvim), [nvim-lint](https://github.com/mfussenegger/nvim-lint), [neocmakelsp](https://github.com/neocmakelsp/neocmakelsp), [Ruff](https://docs.astral.sh/ruff/), [BasedPyright](https://docs.basedpyright.com/), [vtsls](https://github.com/yioneko/vtsls), [Tombi](https://github.com/tombi-toml/tombi), [Kotlin LSP](https://github.com/Kotlin/kotlin-lsp), [shfmt](https://github.com/mvdan/sh), [asm-lsp](https://github.com/bergercookie/asm-lsp), [Air](https://posit-dev.github.io/air/), and the manual-install links above. There is no single community-wide best server for every language and dialect; these are coherent defaults, with constraints documented.
