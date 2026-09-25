# Juri Nvim Programming Cheatsheet v1 — actual config

`Space` is the leader. This file is generated alongside the config and reflects the intentional Juri namespace. Press `?` after a leader prefix for which-key discovery, or run `:Juri` for the transient command center.

## Navigation

| Key | Action |
| --- | --- |
| `gd` | Go to definition |
| `gr` | References |
| `gi` | Implementation |
| `K` | Hover documentation |
| `]d` / `[d` | Next / previous diagnostic |
| `]h` / `[h` | Next / previous Git hunk |
| `]f` / `[f` | Next / previous function |
| `]c` / `[c` | Next / previous class |
| `af` / `if` | Function outer / inner textobject |
| `ac` / `ic` | Class outer / inner textobject |
| `aa` / `ia` | Parameter outer / inner textobject |
| `ao` / `io` | Block outer / inner textobject |
| `al` / `il` | Loop outer / inner textobject |
| `ai` / `ii` | Conditional outer / inner textobject |

## Find

| Key | Action |
| --- | --- |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fr` | Recent files |
| `<leader>fb` | Buffers |
| `<leader>fs` | Symbols in current file |
| `<leader>fw` | Workspace symbols |
| `<leader>fc` | Code symbols |
| `<leader>fp` | Project roots |
| `<leader>fe` | On-demand file explorer |

## Code / LSP / refactoring

| Key | Action |
| --- | --- |
| `<leader>cr` | Rename symbol |
| `<leader>ca` | Code actions |
| `<leader>cf` | Format file or selection |
| `<leader>co` | Organize imports where supported |
| `<leader>ci` | Import / code-action helper |
| `<leader>xe` | Current-buffer problems |
| `<leader>xa` | All problems |
| `gsa` / `gsd` / `gsr` | Add / delete / replace surrounding |
| `<leader>rs` | Refactor picker |
| `<leader>rf` | Extract function |
| `<leader>rx` | Extract variable |
| `<leader>ri` | Inline variable |

## Run / tasks

| Key | Action |
| --- | --- |
| `<leader>r` | Project-aware task picker |
| `:JuriTasks` | Same task picker as a command |
| `<leader>wr` | Run/restart detected `dev` script |
| `<leader>wb` | Open detected/configured web URL |
| `<leader>wo` | Copy detected/configured web URL |

Tasks come from `package.json` scripts, Python project conventions, and optional `.juri-tasks.json` at the project root. For web URLs, `.juri-web.json` may contain `{ "url": "http://localhost:5173" }` or `{ "port": 5173 }`.

## Jupyter notebooks

`.ipynb` files open as Python-style Jupytext cells, with notebook JSON preserved on save.

| Key | Action |
| --- | --- |
| `<leader>ji` | Initialize/select Jupyter kernel |
| `<leader>jr` | Run current code cell |
| `<leader>jj` | Run current cell and move to next |
| `<leader>jv` | Run visual selection |
| `<leader>ja` | Run all code cells |
| `]c` / `[c` | Next / previous notebook cell |
| `<leader>jo` | Open/enter output |
| `<leader>jh` | Hide output |
| `<leader>jc` | Clear current cell output |

## Tests

| Key | Action |
| --- | --- |
| `<leader>tn` | Nearest test |
| `<leader>tf` | Current file |
| `<leader>ta` | Test suite / all |
| `<leader>tl` | Rerun last |
| `<leader>to` | Show test output |

Neotest adapters are installed for Jest, Vitest, and pytest. The adapter uses each project’s local runner/configuration.

## Debug

| Key | Action |
| --- | --- |
| `<leader>db` | Toggle breakpoint |
| `<leader>dd` | Start / continue |
| `<leader>do` | Step over |
| `<leader>dO` | Step out |
| `<leader>di` | Step into |
| `<leader>dr` | Debug REPL |
| `<leader>du` | Toggle DAP UI |
| `<leader>dx` | Terminate |

## Git

| Key | Action |
| --- | --- |
| `<leader>hp` | Preview hunk |
| `<leader>hs` | Stage hunk |
| `<leader>hr` | Reset hunk |
| `<leader>gd` | Diff review picker |
| `<leader>gg` | Lazygit float |
| `<leader>gb` | Temporary current-line blame |

## Terminal

| Key | Action |
| --- | --- |
| `<leader>tt` | Persistent scratch terminal |
| `<leader>td` | Persistent project terminal |
| `<leader>ts` | Persistent shell terminal |
| `<leader>tN` | Node REPL |
| `<leader>tp` | Python REPL / project venv |

`<leader>tn` is intentionally owned by nearest-test; the Node REPL uses capital `N`.

## Project / session

| Key | Action |
| --- | --- |
| `<leader>pp` | Project picker |
| `<leader>pr` | Select and restore project session |
| `<leader>ps` | Save current session |
| `<leader>pl` | Restore last session |
| `<leader>qs` | Restore current project session (LazyVim default) |
| `<leader>ql` | Restore last session (LazyVim default) |

Persistent undo is enabled. Persistence excludes disposable terminal/git buffers from the normal session candidate set.

## AI / Codex sidecar

| Key | Action |
| --- | --- |
| `<leader>aa` | Toggle Juri AI terminal (`juri agent`, falling back to `codex`) |
| `<leader>ae` | Build focused context and open AI |
| `<leader>af` | Build diagnostic context and open AI |
| `<leader>ar` | Build current-change review context and open AI |
| `<leader>ac` | Copy/write focused current-file context |
| `:JuriContext` | Build context without opening AI |
| `:Juri` | Transient command center |
| `:JuriKeys` | Open this file |

Context is written to `~/.local/state/nvim/juri/context.md` and copied to the `+` register. It includes only the current file or selection, current diagnostics, and the current file’s Git diff; it does not dump the repository.
