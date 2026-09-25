local M = {}

local markers = {
  "package.json",
  "pyproject.toml",
  "requirements.txt",
  "Makefile",
  "Cargo.toml",
  "go.mod",
}

local function start_path(buf)
  local path = vim.api.nvim_buf_get_name(buf or 0)
  return path ~= "" and path or vim.uv.cwd()
end

function M.root(buf)
  local path = start_path(buf)
  -- Prefer the nearest manifest. This matters in monorepos where a Python
  -- workspace can contain a separate web package with its own package.json.
  for _, marker in ipairs(markers) do
    local root = vim.fs.root(path, { marker })
    if root then return root end
  end
  return vim.fs.root(path, { ".git" }) or vim.uv.cwd()
end

return M
