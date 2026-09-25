local M = {}

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "Jupyter" })
end

local function is_notebook(bufnr)
  return vim.api.nvim_buf_is_valid(bufnr or 0)
    and vim.api.nvim_buf_get_name(bufnr or 0):match("%.ipynb$") ~= nil
end

local function marker(line)
  local body = line:match("^%s*#%s*%%%%%s*(.*)$")
  if body == nil then return nil end
  return {
    markdown = body:match("^%[markdown%]") ~= nil,
  }
end

local function cells(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local markers = {}
  local preamble_end = 0
  if lines[1] and lines[1]:match("^%s*#%s*%-%-%-%s*$") then
    for index = 2, #lines do
      if lines[index]:match("^%s*#%s*%-%-%-%s*$") then
        preamble_end = index
        break
      end
    end
  end
  for index, line in ipairs(lines) do
    local info = marker(line)
    if info then
      info.line = index
      table.insert(markers, info)
    end
  end

  if #markers == 0 then
    return { { start = 1, finish = #lines, markdown = false } }
  end

  local result = {}
  local first_content_line = preamble_end + 1
  while first_content_line < markers[1].line and lines[first_content_line]:match("^%s*$") do
    first_content_line = first_content_line + 1
  end
  if markers[1].line > first_content_line then
    table.insert(result, { start = first_content_line, finish = markers[1].line - 1, markdown = false })
  end
  for index, info in ipairs(markers) do
    local next_marker = markers[index + 1]
    table.insert(result, {
      start = info.line + 1,
      finish = next_marker and next_marker.line - 1 or #lines,
      markdown = info.markdown,
      marker = info.line,
    })
  end
  return result
end

local function current_cell(bufnr)
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local notebook_cells = cells(bufnr)
  for index, cell in ipairs(notebook_cells) do
    if line >= (cell.marker or cell.start) and line <= math.max(cell.finish, cell.start) then
      return cell, index, notebook_cells
    end
    if line < cell.start then
      return notebook_cells[math.max(index - 1, 1)], math.max(index - 1, 1), notebook_cells
    end
  end
  return notebook_cells[#notebook_cells], #notebook_cells, notebook_cells
end

local function ensure_notebook()
  if not is_notebook(0) then
    notify("This mapping is available for .ipynb buffers", vim.log.levels.WARN)
    return false
  end
  return true
end

function M.next_cell()
  if not ensure_notebook() then return end
  local _, index, notebook_cells = current_cell(0)
  local next_index = index + 1
  if next_index > #notebook_cells then next_index = 1 end
  vim.api.nvim_win_set_cursor(0, { math.max(notebook_cells[next_index].start, 1), 0 })
end

function M.previous_cell()
  if not ensure_notebook() then return end
  local _, index, notebook_cells = current_cell(0)
  local previous_index = index - 1
  if previous_index < 1 then previous_index = #notebook_cells end
  vim.api.nvim_win_set_cursor(0, { math.max(notebook_cells[previous_index].start, 1), 0 })
end

local function evaluate_range(start_line, finish_line)
  if finish_line < start_line then
    notify("Cell is empty", vim.log.levels.WARN)
    return false
  end
  local ok, err = pcall(vim.fn.MoltenEvaluateRange, start_line, finish_line)
  if not ok then
    notify(err, vim.log.levels.ERROR)
    return false
  end
  return true
end

function M.run_current()
  if not ensure_notebook() then return end
  local cell = current_cell(0)
  if cell.markdown then
    notify("Markdown cells are not executable", vim.log.levels.WARN)
    return
  end
  evaluate_range(cell.start, cell.finish)
end

function M.run_current_and_next()
  if not ensure_notebook() then return end
  local cell, index, notebook_cells = current_cell(0)
  if cell.markdown then
    notify("Markdown cells are not executable", vim.log.levels.WARN)
    return
  end
  if evaluate_range(cell.start, cell.finish) then
    local next_index = index + 1
    if next_index <= #notebook_cells then
      vim.schedule(function()
        vim.api.nvim_win_set_cursor(0, { math.max(notebook_cells[next_index].start, 1), 0 })
      end)
    end
  end
end

function M.run_visual()
  if not ensure_notebook() then return end
  local start_line = vim.fn.line("'<")
  local finish_line = vim.fn.line("'>")
  if start_line == 0 or finish_line == 0 then
    notify("No visual selection", vim.log.levels.WARN)
    return
  end
  if start_line > finish_line then start_line, finish_line = finish_line, start_line end
  evaluate_range(start_line, finish_line)
  vim.schedule(function() vim.cmd("normal! gv") end)
end

function M.run_all()
  if not ensure_notebook() then return end
  local executable = {}
  for _, cell in ipairs(cells(0)) do
    if not cell.markdown and cell.finish >= cell.start then
      table.insert(executable, cell)
    end
  end
  if #executable == 0 then
    notify("No executable code cells found", vim.log.levels.WARN)
    return
  end

  -- Molten queues requests for the same kernel; submitting in document order
  -- preserves notebook state and keeps each cell's output separate.
  for _, cell in ipairs(executable) do
    evaluate_range(cell.start, cell.finish)
  end
end

function M.setup()
  local map = vim.keymap.set
  local opts = { silent = true }

  map("n", "<leader>ji", "<cmd>MoltenInit<cr>", vim.tbl_extend("force", opts, { desc = "Jupyter: initialize/select kernel" }))
  map("n", "<leader>jr", M.run_current, vim.tbl_extend("force", opts, { desc = "Jupyter: run current cell" }))
  map("n", "<leader>jj", M.run_current_and_next, vim.tbl_extend("force", opts, { desc = "Jupyter: run cell and move next" }))
  map("x", "<leader>jv", M.run_visual, vim.tbl_extend("force", opts, { desc = "Jupyter: run visual selection" }))
  map("n", "<leader>ja", M.run_all, vim.tbl_extend("force", opts, { desc = "Jupyter: run all code cells" }))

  map("n", "]c", M.next_cell, vim.tbl_extend("force", opts, { desc = "Jupyter: next cell" }))
  map("n", "[c", M.previous_cell, vim.tbl_extend("force", opts, { desc = "Jupyter: previous cell" }))

  map("n", "<leader>jo", "<cmd>noautocmd MoltenEnterOutput<cr>", vim.tbl_extend("force", opts, { desc = "Jupyter: open/enter output" }))
  map("n", "<leader>jh", "<cmd>MoltenHideOutput<cr>", vim.tbl_extend("force", opts, { desc = "Jupyter: hide output" }))
  map("n", "<leader>jc", "<cmd>MoltenDelete<cr>", vim.tbl_extend("force", opts, { desc = "Jupyter: clear current output" }))
end

return M
