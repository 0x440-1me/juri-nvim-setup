local M = {}

local function root() return require("juri.projects").root() end

local function current_selection()
  local mode = vim.fn.mode()
  if not mode:match("^[vV]") then return nil end
  local start = vim.fn.getpos("'<")
  local finish = vim.fn.getpos("'>")
  if start[2] > finish[2] then start, finish = finish, start end
  local lines = vim.api.nvim_buf_get_lines(0, start[2] - 1, finish[2], false)
  if #lines == 0 then return nil end
  if mode == "v" then
    lines[1] = lines[1]:sub(start[3])
    lines[#lines] = lines[#lines]:sub(1, finish[3])
  end
  return table.concat(lines, "\n")
end

local function context_path() return vim.fn.stdpath("state") .. "/juri/context.md" end

function M.context(prompt)
  local path = vim.fn.expand("%:p")
  local lines = {
    "# Juri coding context", "", "## Project", "- root: " .. root(),
    "- file: " .. (path ~= "" and path or "[No file]"), "- filetype: " .. vim.bo.filetype, "",
  }
  local selection = current_selection()
  if selection then
    vim.list_extend(lines, { "## Selected code", "", "```" .. vim.bo.filetype })
    vim.list_extend(lines, vim.split(selection, "\n", { plain = true }))
    vim.list_extend(lines, { "```", "" })
  else
    local content = vim.api.nvim_buf_get_lines(0, 0, math.min(vim.api.nvim_buf_line_count(0), 800), false)
    vim.list_extend(lines, { "## Current file", "", "```" .. vim.bo.filetype })
    vim.list_extend(lines, content)
    vim.list_extend(lines, { "```", "" })
  end
  local diagnostics = vim.diagnostic.get(0)
  if #diagnostics > 0 then
    lines[#lines + 1] = "## Diagnostics"
    for _, diagnostic in ipairs(diagnostics) do
      lines[#lines + 1] = string.format("- line %d: %s", diagnostic.lnum + 1, diagnostic.message)
    end
    lines[#lines + 1] = ""
  end
  if path ~= "" and vim.fn.executable("git") == 1 then
    local diff = vim.system({ "git", "diff", "--", path }, { cwd = root() }):wait()
    if diff.code == 0 and diff.stdout ~= "" then
      vim.list_extend(lines, { "## Current file Git diff", "", "```diff", vim.trim(diff.stdout), "```", "" })
    end
  end
  if prompt then vim.list_extend(lines, { "## Suggested request", "", prompt, "" }) end
  vim.fn.mkdir(vim.fn.fnamemodify(context_path(), ":h"), "p")
  vim.fn.writefile(lines, context_path())
  vim.fn.setreg("+", table.concat(lines, "\n"))
  vim.notify("Context copied and written to " .. context_path(), vim.log.levels.INFO, { title = "Juri AI" })
  return context_path()
end

function M.open()
  local command = vim.fn.executable("juri") == 1 and { "juri", "agent" } or { "codex" }
  Snacks.terminal.toggle(command, {
    cwd = root(),
    interactive = true,
    win = { style = "terminal", position = "float", border = "rounded", height = 0.65, width = 0.88 },
  })
end

function M.explain() M.context("Explain this code and identify the important design constraints."); M.open() end
function M.fix() M.context("Help fix the current diagnostic(s), showing a minimal safe patch."); M.open() end
function M.review() M.context("Review the current changes for correctness, regressions, and missing tests."); M.open() end

return M
