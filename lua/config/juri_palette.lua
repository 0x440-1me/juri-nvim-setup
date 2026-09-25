-- The Juri palette lives in Omarchy's active theme state. Reading it here
-- keeps Neovim synchronized with every `juri-theme set …` operation without
-- adding another colorscheme plugin or duplicating palette files.
local M = {}

local fallback = {
  background = "#0B0913",
  dark_background = "#11101A",
  darker_background = "#080711",
  lighter_background = "#181625",
  foreground = "#F2EDF7",
  muted = "#A69CAD",
  accent = "#FF4FA3",
  red = "#FF3F67",
  green = "#B7FF68",
  cyan = "#72CFFF",
  blue = "#6C83FF",
  magenta = "#C9A7FF",
  yellow = "#E8C77A",
}

function M.colors()
  local colors = vim.deepcopy(fallback)
  local file = vim.fn.expand("~/.local/state/omarchy/current/theme/colors.toml")
  for _, line in ipairs(vim.fn.readfile(file)) do
    local key, value = line:match('^([%w_]+)%s*=%s*"(#[%x]+)"')
    if key and value then colors[key] = value end
  end
  return colors
end

function M.apply()
  local c = M.colors()
  local set = vim.api.nvim_set_hl
  set(0, "Normal", { fg = c.foreground, bg = c.background })
  set(0, "NormalFloat", { fg = c.foreground, bg = c.dark_background })
  set(0, "FloatBorder", { fg = c.accent, bg = c.dark_background })
  set(0, "CursorLine", { bg = c.lighter_background })
  set(0, "CursorLineNr", { fg = c.accent, bold = true })
  set(0, "LineNr", { fg = c.muted })
  set(0, "Visual", { bg = c.lighter_background })
  set(0, "Search", { fg = c.darker_background, bg = c.accent })
  set(0, "IncSearch", { fg = c.darker_background, bg = c.cyan })
  set(0, "Comment", { fg = c.muted, italic = true })
  set(0, "DiagnosticError", { fg = c.red })
  set(0, "DiagnosticWarn", { fg = c.yellow })
  set(0, "DiagnosticInfo", { fg = c.cyan })
  set(0, "DiagnosticHint", { fg = c.magenta })
end

return M
