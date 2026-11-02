# Debugging in Neovim

The debugger UI is nvim-dap with dap-ui. Installed adapters provide native, Python, JavaScript/TypeScript/browser, Lua, Bash, Java/Kotlin and embedded support. CMake supplies its own adapter. Additional runtime-dependent profiles are clearly marked below.

## Start here

1. Restart Neovim after this change so JDT LS loads its Java debug bundle.
2. Open a source file, set a breakpoint with `<Space>b`, and press `F5`.
3. Choose the launch/attach profile. Build compiled programs with symbols first, and select the resulting executable.
4. Arguments are entered as a JSON array, for example `["--verbose", "a file.txt"]`. Cancel or leave a required prompt empty to abort.
5. Use `:DebugInfo` for executable availability, and `:Debugging` to reopen this guide.

`F5` continues, `F6` stops, `F10` steps over, `F11` steps in, and `F12` steps out. `<Space>B` sets a conditional breakpoint; `<Space>lp` sets a logpoint. `<Space>du` toggles the UI, `<Space>de` evaluates an expression, `<Space>dP` pauses, `<Space>dc` runs to the cursor, `<Space>dC` clears breakpoints, `<Space>dr` opens the REPL, and `<Space>dl` repeats the last configuration. Existing hover/preview/stack/scopes shortcuts remain.

`:DebugInstall` installs the selected Mason adapters. The Ansible environment is separate from Mason; reproduction commands appear below. No debugger, application, container or hardware probe starts simply because a file is opened.

## Coverage and limits

| Language / category | Configuration | Requirements / limitations |
|---|---|---|
| C / C++ | Native LLDB launch and attach | On this Mac, Xcode's lldb-dap is the default. Build with `-g -O0` or CMake Debug. Attach may require macOS process-debug permission. |
| Rust | Native LLDB launch and attach | Build with Cargo's debug profile; choose the executable under target/debug. Complex Rust formatting varies by LLDB version. |
| Swift | Xcode LLDB launch | Build with debug information; Swift packages can use `swift build`. Signed apps/device targets require their normal platform tooling. |
| x86 / ARM Assembly | Native LLDB launch and attach | Build/link debug information. Local ARM and local x86 are different targets; Rosetta/cross-target/probe support must exist independently. |
| Fortran | Local LLDB source-stepping fallback; GNU GDB template for compatible targets | Tested source breakpoint/stack on this Mac. Apple LLDB lacks the Fortran type system: locals and expression evaluation were unavailable. Use a compatible GNU GDB on Linux/remote for full language inspection. |
| Ada / Pascal / Modula-2 | Native source-stepping fallback; GNU GDB on compatible platforms | Compiler, symbols and debugger language support are required. LLDB on this Mac is not a full replacement for GNU language-aware debugging. These profiles were not validated with each compiler. |
| COBOL | Native stepping for compiled GnuCOBOL binaries | Build with GnuCOBOL debugging/source-location options. COBOL-to-C mappings and variables vary. This is not IBM z/OS/enterprise COBOL debugging. |
| Python | debugpy: file, module, attach | Uses an active virtualenv/Conda env, then project .venv/venv, then python3. A module profile can run pytest with suitable arguments; no test framework is installed automatically. |
| JavaScript / TypeScript / JSX / TSX | Microsoft js-debug: Node launch/attach; Chrome/Firefox web launch | Build/transpile TypeScript with source maps first. The TypeScript profile asks for compiled JavaScript. Start your development web server separately. Use project launch.json for tsx/ts-node, npm scripts, custom loaders or build paths. |
| HTML / CSS / SCSS / Less | Browser application profiles | Debug JavaScript in the page; this does not make markup/styles executable source code. Use browser developer tools for DOM/style inspection. |
| Lua scripts | Local Lua Debugger using LuaJIT | The installed adapter supports Lua 5.1–5.3/LuaJIT. Your Homebrew lua is 5.5, so the default script profile explicitly uses LuaJIT rather than claiming 5.5 support. Select a suitable adapter/interpreter for 5.5-specific scripts. |
| Neovim Lua / configuration | one-small-step-for-vimkind (OSV) | In the Neovim instance being debugged run :DebugListen. In a second instance open the Lua source, set breakpoints, and choose the OSV attach profile. It listens on 127.0.0.1:8086. |
| Vimscript | Built-in Vim debugger via :DebugVim | Open a Vimscript file and run :DebugVim, or pass an explicit file. This executes `:debug source` and uses Vim's debug commands, not DAP's F-key controls. |
| Bash | bash-debug-adapter + bundled bashdb | Uses modern Homebrew Bash. The debugger initially stops near the beginning; continue to your breakpoint. In expressions use `$variable` for Bash expansion. |
| Zsh | No Bash DAP profile | Bashdb cannot debug Zsh syntax correctly. A separately installed zshdb can be used in a terminal; no native DAP bridge is assumed. |
| Java | java-debug bundle hosted in JDT LS + nvim-jdtls | Wait for JDT project import/build to finish. F5 discovers main classes; localhost:5005 attach is also provided. Main class, classpath, source path and target JDK must match the project. |
| Kotlin / JVM | kotlin-debug-adapter: launch main class or attach | Build the JVM project first. Supply the main class such as example.MainKt; Gradle/Maven project discovery is adapter-dependent. Use launch.json for explicit classpaths. Kotlin/Native can use a native binary debugger but is not covered by the JVM profile. |
| CMake | Built-in CMake DAP over a local socket | CMake 3.27+ built with debugger support. Profiles debug configure or a standalone `cmake -P` script. Configure executes CMake commands and writes the chosen build directory. |
| Ansible | Ansibug: current playbook | Isolated Python environment includes Ansibug and ansible-core. Tasks execute normally: pick the correct inventory/limit/check-mode arguments for your target. No playbook is started automatically. Ansible variables are evaluated as expressions such as `value`. |
| Arduino / embedded ARM | Cortex-Debug adapter + editable OpenOCD template | Requires a supported MCU, probe/debug server, ELF with symbols, toolchain GDB and board configuration. Classic AVR boards often need a different toolchain/hardware and are not Cortex targets. No board/probe was assumed or connected. |
| CUDA | Host-code LLDB profile; Linux CUDA-GDB/MI remote template | Apple Silicon has no local NVIDIA CUDA GPU debugging. GPU sessions require a supported NVIDIA Linux target and CUDA-GDB, normally via SSH/source-path mapping. |
| Julia | Optional DebugAdapter.jl launch profile | Julia is not installed here. Install the package into the dedicated debug environment as shown below. Runtime execution was not tested. |
| R | Experimental vscDebugger attach | R and vscDebugger are not installed here. Requires an explicitly started .vsc.listenForDAP server; custom-socket/flow-control requirements can limit stepping in a generic DAP client. Not advertised as a fully tested R workflow. |
| SWI-Prolog | Optional debug_adapter pack profile | Requires SWI-Prolog plus the standalone swipl_debug_adapter launcher on PATH. Dialect/runtime-specific; not tested here. |
| Tcl / SDC / XDC / UPF | Optional TclProDebug profile | Build TclProDebug's parser extension and set TCL_DEBUG_ADAPTER to its bin/debugadapter path. Experimental; vendor tools' Tcl interpreters may not support instrumentation. |
| MATLAB | Not enabled by default | MATLAB is absent. The available community bridge currently documents a forked nvim-dap requirement and was not validated on this Mac. Native MATLAB debugging remains the dependable route until that runtime/workflow can be tested. |
| AWK | No installed DAP profile | GNU gawk provides a native `-D` debugger; macOS awk does not. A DAP bridge is not assumed. |
| Common Lisp / Scheme | No general DAP profile | Use the implementation's REPL/debugger (for example SBCL restarts or a SLIME/SWANK workflow). These are not interchangeable with a C debugger on the Lisp executable. |
| Make / Autotools | No default source DAP profile | GNU Make/remake tracing/debugger and Autoconf traces are separate tools. Programs built by these systems use their language's debugger. |
| VHDL / Verilog | No generic source DAP profile | Use a supported simulator and waveform/HDL debugger. Cortex/LLDB do not inspect RTL signal semantics. |
| XML / TOML / YAML / JSON / BibTeX / Markdown / LaTeX / regex / tmux / DOT / Doxygen / gnuplot / FlatBuffers | No universal executable debugger | Debug the consuming application, generator, rendering pipeline or host language. Ansible is the intentional executable-YAML exception. LaTeX macro tracing and runtime-specific tools remain separate. |
| Docker / Podman | Use the application's debugger | Python/Node/JVM attach profiles work through explicitly exposed or tunneled loopback ports. Configure source maps/path mappings. A container definition itself is not a program to step through. |

## Project configurations

Global profiles cover common cases. Put project-specific configurations in `.vscode/launch.json`. The existing nvim-dap loader handles JSON comments and supported inputs. This configuration additionally discovers the nearest launch.json above the current file when Neovim was opened outside the project, and resolves `${workspaceFolder}` relative to that project.

Editable examples are under `~/.config/nvim/debug-examples/`: native, Python, web, JVM, CMake, GNU GDB on Linux, Cortex/OpenOCD, and CUDA over SSH. Copy an appropriate example into your project's `.vscode/launch.json` and replace paths/placeholders. Do not expect VS Code extension commands or preLaunchTask/tasks.json automation to work in Neovim; build/start the project explicitly first.

For native programs, debug information must describe the sources currently open in the editor. Optimized code can move or remove lines/variables. Preserve source maps for transpiled web code. Remote files need explicit path mapping.

On this ARM Mac the installed Homebrew GDB targets x86_64; it is not a verified local ARM debugger. The existing CodeLLDB installation also failed its local launch test. Xcode LLDB passed the native tests and is the macOS default. CodeLLDB remains an installed adapter for configurations/platforms where it works; an installed path in :DebugInfo does not establish runtime compatibility.

## Additional runtime setup

### Ansible

This machine has a dedicated environment under `~/.local/share/nvim/debug/ansibug`. To reproduce it elsewhere:

```sh
python3 -m venv ~/.local/share/nvim/debug/ansibug
~/.local/share/nvim/debug/ansibug/bin/python -m pip install ansibug ansible-core
```

Set `ANSIBUG_PYTHON` to use another environment that has both packages and your project collections/dependencies. The installed adapter is a preview; use project-compatible Ansible versions.

### Julia

After installing Julia:

```sh
julia --project="$HOME/.local/share/nvim/debug/julia" -e 'using Pkg; Pkg.add("DebugAdapter")'
```

The supplied `scripts/julia-debug.jl` starts the adapter on a dynamically selected loopback port. Set `JULIA_DEBUG_PROJECT` to use a different adapter environment. The application project still needs its own dependencies instantiated.

### R, Prolog and Tcl

For R, follow [vscDebugger](https://github.com/ManuelHentschel/vscDebugger) and its [attach configuration](https://github.com/ManuelHentschel/VSCode-R-Debugger/blob/master/configuration.md). The configured port is 18721. This profile is experimental and does not implement the VS Code extension's extra socket/UI protocol.

For Prolog, follow the [SWI-Prolog debug_adapter pack](https://github.com/eshelyaron/debug_adapter), install its launcher and verify the runtime-specific launch arguments before relying on the optional profile.

For Tcl, follow [TclProDebug](https://github.com/puremourning/TclProDebug) and point `TCL_DEBUG_ADAPTER` at its adapter script. The example uses tclsh and current-file instrumentation; simulator/vendor command extensions need separate testing.

For Lua scripts, `NVIM_DEBUG_LUA` can select another supported interpreter. `NVIM_DEBUG_BASH` selects an explicit Bash 4+ interpreter. Neither changes your login shell.

## Validation

Executed end-to-end source-breakpoint, stack and value-inspection checks for C, Rust, Swift, Python, Node.js, LuaJIT, Bash, Java, CMake and a local-only Ansible playbook. Kotlin/JVM, Firefox, Cortex-Debug, OpenDebugAD7 (cppdbg) and GNU GDB passed DAP initialization checks. Fortran reached a source breakpoint/stack but failed locals and expression inspection on Apple LLDB, as documented above. Config compilation, adapter mapping, project launch.json discovery and Java bundle configuration checks passed. Tests use small local sample programs; no hardware, remote host, GPU target, user playbook or user project is launched during verification. Optional runtimes, complex project builds and every adapter feature are not covered by a protocol-startup test.

## Upstream references

[nvim-dap](https://github.com/mfussenegger/nvim-dap), [LLDB DAP](https://github.com/llvm/llvm-project/tree/main/lldb/tools/lldb-dap), [debugpy](https://github.com/microsoft/debugpy), [js-debug](https://github.com/microsoft/vscode-js-debug), [nvim-jdtls](https://github.com/mfussenegger/nvim-jdtls), [Kotlin debugger](https://github.com/fwcd/kotlin-debug-adapter), [Local Lua Debugger](https://github.com/tomblind/local-lua-debugger-vscode), [OSV](https://github.com/jbyuki/one-small-step-for-vimkind), [Bash debugger](https://github.com/rogalmic/vscode-bash-debug), [CMake debugger](https://cmake.org/cmake/help/latest/manual/cmake.1.html#cmdoption-cmake-debugger), [Ansibug](https://jborean93.github.io/ansibug/), and [Cortex-Debug](https://github.com/Marus/cortex-debug).
