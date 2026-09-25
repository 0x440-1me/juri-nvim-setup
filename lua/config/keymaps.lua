-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set
local function opts(desc, extra)
  return vim.tbl_extend("force", { desc = desc, silent = true }, extra or {})
end

local function apply()

-- Fast project navigation. Snacks is the existing picker spine.
map("n", "<leader>ff", function() Snacks.picker.files() end, opts("Find Files"))
map("n", "<leader>fg", function() Snacks.picker.grep() end, opts("Live Grep"))
map("n", "<leader>fr", function() Snacks.picker.recent() end, opts("Recent Files"))
map("n", "<leader>fb", function() Snacks.picker.buffers() end, opts("Buffers"))
map("n", "<leader>fs", function() Snacks.picker.lsp_symbols() end, opts("File Symbols"))
map("n", "<leader>fw", function() Snacks.picker.lsp_workspace_symbols() end, opts("Workspace Symbols"))
map("n", "<leader>fc", function() Snacks.picker.lsp_symbols() end, opts("Code Symbols"))
map("n", "<leader>fp", function() Snacks.picker.projects() end, opts("Projects"))

-- LSP and refactoring.
map("n", "<leader>cr", vim.lsp.buf.rename, opts("Rename Symbol"))
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, opts("Code Action"))
map({ "n", "x" }, "<leader>cf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, opts("Format"))
map("n", "<leader>co", function()
  if LazyVim.lsp.action["source.organizeImports"] then
    LazyVim.lsp.action["source.organizeImports"]()
  else
    vim.lsp.buf.code_action()
  end
end, opts("Organize Imports"))
map({ "n", "x" }, "<leader>ci", vim.lsp.buf.code_action, opts("Import / Code Action"))
map("n", "]d", function() vim.diagnostic.goto_next({ float = true }) end, opts("Next Diagnostic"))
map("n", "[d", function() vim.diagnostic.goto_prev({ float = true }) end, opts("Previous Diagnostic"))
map("n", "<leader>xe", function() vim.cmd("Trouble diagnostics toggle filter.buf=0") end, opts("Buffer Problems"))
map("n", "<leader>xa", function() vim.cmd("Trouble diagnostics toggle") end, opts("All Problems"))

-- Git: signs for local motion, transient UI for review.
map("n", "]h", function() require("gitsigns").next_hunk() end, opts("Next Hunk"))
map("n", "[h", function() require("gitsigns").prev_hunk() end, opts("Previous Hunk"))
map("n", "<leader>hp", function() require("gitsigns").preview_hunk() end, opts("Preview Hunk"))
map("n", "<leader>hs", function() require("gitsigns").stage_hunk() end, opts("Stage Hunk"))
map("n", "<leader>hr", function() require("gitsigns").reset_hunk() end, opts("Reset Hunk"))
map("n", "<leader>gd", function() Snacks.picker.git_diff() end, opts("Review Git Diff"))
map("n", "<leader>gg", function() Snacks.lazygit() end, opts("Lazygit"))
map("n", "<leader>gb", function() require("gitsigns").blame_line({ full = true }) end, opts("Blame Line"))

-- Persistent, floating terminals. `<leader>tn` is reserved for nearest test;
-- the Node REPL is intentionally capital-N to keep tests discoverable.
map("n", "<leader>tt", function() require("juri.tasks").terminal("scratch", vim.fn.getcwd()) end, opts("Scratch Terminal"))
map("n", "<leader>td", function() require("juri.tasks").terminal("project", require("juri.projects").root()) end, opts("Project Terminal"))
map("n", "<leader>ts", function() require("juri.tasks").terminal("shell", vim.fn.getcwd()) end, opts("Shell Terminal"))
map("n", "<leader>tN", function() require("juri.tasks").terminal("node", require("juri.projects").root(), { "node" }) end, opts("Node REPL"))
map("n", "<leader>tp", function() require("juri.tasks").terminal("python", require("juri.projects").root(), { require("juri.tasks").python(), "-q" }) end, opts("Python REPL"))

-- Tests: the adapter decides whether the project is Jest, Vitest, or pytest.
map("n", "<leader>tn", function() require("juri.tests").nearest() end, opts("Nearest Test"))
map("n", "<leader>tf", function() require("juri.tests").file() end, opts("Test Current File"))
map("n", "<leader>ta", function() require("juri.tests").all() end, opts("Test Suite"))
map("n", "<leader>tl", function() require("juri.tests").last() end, opts("Rerun Last Test"))
map("n", "<leader>to", function() require("juri.tests").output() end, opts("Test Output"))

-- DAP. The remapped `do` / `dO` follow the requested step-over / step-out order.
map("n", "<leader>db", function() require("dap").toggle_breakpoint() end, opts("Toggle Breakpoint"))
map("n", "<leader>dd", function() require("dap").continue() end, opts("Start / Continue Debug"))
map("n", "<leader>do", function() require("dap").step_over() end, opts("Step Over"))
map("n", "<leader>dO", function() require("dap").step_out() end, opts("Step Out"))
map("n", "<leader>di", function() require("dap").step_into() end, opts("Step Into"))
map("n", "<leader>dr", function() require("dap").repl.toggle() end, opts("Debug REPL"))
map("n", "<leader>du", function() require("dapui").toggle({}) end, opts("Debug UI"))
map("n", "<leader>dx", function() require("dap").terminate() end, opts("Terminate Debug"))

-- Juri modules.
map("n", "<leader>r", function() require("juri.tasks").pick() end, opts("Run / Tasks"))
map("n", "<leader>wr", function() require("juri.web").run() end, opts("Run Web Dev Server"))
map("n", "<leader>wb", function() require("juri.web").open() end, opts("Open Web App"))
map("n", "<leader>wo", function() require("juri.web").copy_url() end, opts("Copy Web URL"))
map("n", "<leader>pp", function() Snacks.picker.projects() end, opts("Project Picker"))
map("n", "<leader>pr", function() require("persistence").select() end, opts("Restore Project Session"))
map("n", "<leader>ps", function() require("persistence").save() end, opts("Save Project Session"))
map("n", "<leader>pl", function() require("persistence").load({ last = true }) end, opts("Restore Last Session"))
map("n", "<leader>aa", function() require("juri.ai").open() end, opts("AI Sidecar"))
map({ "n", "x" }, "<leader>ae", function() require("juri.ai").explain() end, opts("Explain Code"))
map({ "n", "x" }, "<leader>af", function() require("juri.ai").fix() end, opts("Fix Diagnostic"))
map("n", "<leader>ar", function() require("juri.ai").review() end, opts("Review Changes"))
map({ "n", "x" }, "<leader>ac", function() require("juri.ai").context() end, opts("Build AI Context"))

end

-- LazyVim and lazy-loaded extras register their own key handlers on startup.
-- Reapply this small user layer after that event so the documented Juri
-- namespace is the actual source of truth.
apply()
vim.schedule(apply)
