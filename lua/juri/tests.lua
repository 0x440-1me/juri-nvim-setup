local M = {}

local function with_neotest(action)
  local ok, neotest = pcall(require, "neotest")
  if not ok then
    vim.notify("Test integration is not installed yet", vim.log.levels.WARN, { title = "Juri Tests" })
    return
  end
  action(neotest)
end

local function summary_open()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "neotest-summary" then return true end
  end
  return false
end

local function run_after_discovery(n, args, target)
  local transient_summary = not summary_open()
  if transient_summary then n.summary.open({}) end

  local attempts = 0
  local function ready()
    for _, adapter_id in ipairs(n.state.adapter_ids()) do
      local tree = n.state.positions(adapter_id)
      if tree and (not target or tree:get_key(target)) then return true end
    end
    return false
  end

  local function try_run()
    attempts = attempts + 1
    if ready() or attempts >= 30 then
      if transient_summary then n.summary.close() end
      if ready() then
        n.run.run(args)
      else
        vim.notify("Test discovery timed out", vim.log.levels.WARN, { title = "Juri Tests" })
      end
      return
    end
    vim.defer_fn(try_run, 100)
  end
  try_run()
end

function M.nearest()
  with_neotest(function(n)
    run_after_discovery(n, nil, vim.fn.expand("%:p"))
  end)
end

function M.file()
  with_neotest(function(n)
    local path = vim.fn.expand("%:p")
    run_after_discovery(n, path, path)
  end)
end

function M.all()
  with_neotest(function(n)
    local root = require("juri.projects").root()
    run_after_discovery(n, root, root)
  end)
end

function M.last() with_neotest(function(n) n.run.run_last() end) end
function M.output() with_neotest(function(n) n.output.open({ enter = true, auto_close = true }) end) end

return M
