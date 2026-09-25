local palette = require("config.juri_palette")

return {
  {
    "LazyVim/LazyVim",
    opts = function()
      local group = vim.api.nvim_create_augroup("JuriTacticalPalette", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = function() vim.schedule(palette.apply) end,
      })
      vim.schedule(palette.apply)
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local c = palette.colors()
      local function project()
        local root = require("juri.projects").root()
        return vim.fn.fnamemodify(root, ":t")
      end
      local function lsp_status()
        local clients = vim.lsp.get_clients({ bufnr = 0 })
        if #clients == 0 then return "" end
        local names = vim.tbl_map(function(client) return client.name end, clients)
        return "󰒋 " .. table.concat(names, ",")
      end
      opts.options = opts.options or {}
      opts.options.theme = {
        normal = { a = { fg = c.darker_background, bg = c.accent, gui = "bold" }, b = { fg = c.foreground, bg = c.dark_background }, c = { fg = c.muted, bg = c.background } },
        insert = { a = { fg = c.darker_background, bg = c.cyan, gui = "bold" } },
        visual = { a = { fg = c.darker_background, bg = c.magenta, gui = "bold" } },
        replace = { a = { fg = c.darker_background, bg = c.red, gui = "bold" } },
        command = { a = { fg = c.darker_background, bg = c.green, gui = "bold" } },
        inactive = { a = { fg = c.muted, bg = c.background }, b = { fg = c.muted, bg = c.background }, c = { fg = c.muted, bg = c.background } },
      }
      opts.sections = {
        lualine_a = { { "mode", fmt = function(mode) return " " .. mode .. " " end } },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { project, { "filename", path = 1, symbols = { modified = " ●", readonly = " " } } },
        lualine_x = { lsp_status, "encoding", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      }
      return opts
    end,
  },
}
