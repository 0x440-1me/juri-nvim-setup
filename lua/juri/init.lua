local M = {}

local function edit_keys()
  local path = vim.fn.stdpath("config") .. "/JURI_KEYBINDS.md"
  vim.cmd.edit(vim.fn.fnameescape(path))
end

function M.setup()
  if vim.g.juri_commands_ready then return end
  vim.g.juri_commands_ready = true
  vim.api.nvim_create_user_command("JuriKeys", edit_keys, { desc = "Open Juri's actual keymap reference" })
  vim.api.nvim_create_user_command("JuriTasks", function() require("juri.tasks").pick() end, { desc = "Pick a project task" })
  vim.api.nvim_create_user_command("JuriWeb", function() require("juri.web").open() end, { desc = "Open the configured project web URL" })
  vim.api.nvim_create_user_command("JuriContext", function() require("juri.ai").context() end, { desc = "Build focused AI context" })
  vim.api.nvim_create_user_command("Juri", function()
    local items = {
      { "Projects", function() Snacks.picker.projects() end },
      { "Search", function() Snacks.picker() end },
      { "Run", function() require("juri.tasks").pick() end },
      { "Tests", function() require("juri.tests").nearest() end },
      { "Debug", function() require("dap").continue() end },
      { "Git", function() Snacks.lazygit() end },
      { "Terminal", function() require("juri.tasks").terminal("project", require("juri.projects").root()) end },
      { "AI", function() require("juri.ai").open() end },
      { "Web", function() require("juri.web").open() end },
      { "Keys", edit_keys },
    }
    Snacks.picker.select(items, {
      prompt = "Juri Command Center",
      format_item = function(item) return item[1] end,
    }, function(item)
      if item then item[2]() end
    end)
  end, { desc = "Open Juri's transient command center" })
end

return M
