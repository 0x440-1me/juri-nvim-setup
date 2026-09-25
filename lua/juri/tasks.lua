local M = {}

local function exists(path)
  return vim.uv.fs_stat(path) ~= nil
end

local function read_json(path)
  if not exists(path) then return nil end
  local ok, decoded = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
  return ok and decoded or nil
end

local function package_manager(root)
  local candidates = {
    { "pnpm-lock.yaml", "pnpm" },
    { "yarn.lock", "yarn" },
    { "bun.lock", "bun" },
    { "bun.lockb", "bun" },
    { "package-lock.json", "npm" },
  }
  for _, candidate in ipairs(candidates) do
    if exists(root .. "/" .. candidate[1]) and vim.fn.executable(candidate[2]) == 1 then
      return candidate[2]
    end
  end
  for _, name in ipairs({ "pnpm", "yarn", "bun", "npm" }) do
    if vim.fn.executable(name) == 1 then return name end
  end
  return "npm"
end

function M.python()
  local root = require("juri.projects").root()
  for _, path in ipairs({ root .. "/.venv/bin/python", root .. "/venv/bin/python" }) do
    if vim.fn.executable(path) == 1 then return path end
  end
  return vim.fn.executable("python3") == 1 and "python3" or "python"
end

local function terminal_opts(root)
  return {
    cwd = root,
    interactive = true,
    win = { style = "terminal", position = "float", border = "rounded", height = 0.45, width = 0.9 },
  }
end

function M.terminal(kind, root, cmd)
  root = root or vim.uv.cwd()
  local commands = {
    scratch = nil,
    project = nil,
    shell = nil,
    node = cmd or { "node" },
    python = cmd or { M.python(), "-q" },
  }
  Snacks.terminal.toggle(commands[kind] or cmd, terminal_opts(root))
end

function M.run_command(command, root, title)
  if not command or command == "" then
    vim.notify("No task command found", vim.log.levels.WARN, { title = "Juri Tasks" })
    return
  end
  Snacks.terminal.toggle({ vim.o.shell, vim.o.shellcmdflag, command }, vim.tbl_extend("force", terminal_opts(root), {
    env = { JURI_TASK = title or "task" },
  }))
end

function M.package_scripts(root)
  local pkg = read_json(root .. "/package.json")
  return pkg and pkg.scripts or {}, pkg
end

function M.run_script(name)
  local root = require("juri.projects").root()
  local scripts = M.package_scripts(root)
  if not scripts[name] then
    vim.notify("package.json has no `" .. name .. "` script", vim.log.levels.WARN, { title = "Juri Tasks" })
    return
  end
  M.run_command(package_manager(root) .. " run " .. vim.fn.shellescape(name), root, name)
end

local function add(items, label, command, root)
  if command and command ~= "" then items[#items + 1] = { label = label, command = command, root = root } end
end

function M.items()
  local root = require("juri.projects").root()
  local items = {}
  local scripts, pkg = M.package_scripts(root)
  local manager = package_manager(root)
  local common = { "dev", "start", "build", "lint", "typecheck", "test" }
  for _, name in ipairs(common) do
    if scripts[name] then add(items, "package · " .. name, manager .. " run " .. vim.fn.shellescape(name), root) end
  end
  for _, name in ipairs(vim.tbl_keys(scripts)) do
    if not vim.tbl_contains(common, name) then
      add(items, "package · " .. name, manager .. " run " .. vim.fn.shellescape(name), root)
    end
  end
  if vim.bo.filetype == "python" then
    add(items, "python · current file", M.python() .. " " .. vim.fn.shellescape(vim.fn.expand("%:p")), root)
  end
  if exists(root .. "/pyproject.toml") or exists(root .. "/pytest.ini") or exists(root .. "/tests") then
    add(items, "python · pytest", M.python() .. " -m pytest", root)
    add(items, "python · Ruff check", "ruff check .", root)
    add(items, "python · Ruff format", "ruff format .", root)
  end
  local custom = read_json(root .. "/.juri-tasks.json")
  if custom then
    for name, command in pairs(custom) do
      if type(command) == "string" then add(items, "custom · " .. name, command, root) end
    end
  end
  table.sort(items, function(a, b) return a.label < b.label end)
  return items
end

function M.pick()
  local items = M.items()
  vim.ui.select(items, {
    prompt = "Run task · " .. vim.fn.fnamemodify(require("juri.projects").root(), ":t"),
    format_item = function(item) return item.label end,
  }, function(item)
    if item then M.run_command(item.command, item.root, item.label) end
  end)
end

return M
