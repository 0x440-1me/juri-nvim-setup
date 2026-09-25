local M = {}

local function read_json(path)
  if vim.uv.fs_stat(path) == nil then return nil end
  local ok, decoded = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
  return ok and decoded or nil
end

function M.url()
  local root = require("juri.projects").root()
  local config = read_json(root .. "/.juri-web.json") or read_json(root .. "/.juri.json") or {}
  if config.url then return config.url end
  if config.port then return "http://localhost:" .. tostring(config.port) end
  local pkg = read_json(root .. "/package.json") or {}
  local deps = vim.tbl_extend("force", {}, pkg.dependencies or {}, pkg.devDependencies or {})
  local port = deps.next and 3000 or deps.vite and 5173 or 3000
  return "http://localhost:" .. port
end

function M.run()
  local root = require("juri.projects").root()
  local scripts = require("juri.tasks").package_scripts(root)
  if not scripts.dev then
    vim.notify("No `dev` script found. Add one or use :JuriTasks.", vim.log.levels.WARN, { title = "Juri Web" })
    return
  end
  require("juri.tasks").run_script("dev")
end

function M.open()
  local url = M.url()
  vim.system({ "xdg-open", url }, { detach = true })
  vim.notify("Opened " .. url, vim.log.levels.INFO, { title = "Juri Web" })
end

function M.copy_url()
  local url = M.url()
  vim.fn.setreg("+", url)
  vim.notify("Copied " .. url, vim.log.levels.INFO, { title = "Juri Web" })
end

return M
