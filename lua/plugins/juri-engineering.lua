return {
  -- The default language extras do not add HTML/CSS/Bash servers by themselves.
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      for _, server in ipairs({
        "html",
        "cssls",
        "bashls",
        "sqlls",
        "dockerls",
        "docker_compose_language_service",
      }) do
        opts.servers[server] = opts.servers[server] or {}
      end
      opts.servers.lua_ls = vim.tbl_deep_extend("force", opts.servers.lua_ls or {}, {
        settings = { Lua = { workspace = { checkThirdParty = false } } },
      })
      opts.servers.sqlls = { enabled = false }
    end,
  },

  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.list_extend(opts.ensure_installed or {}, {
        "prettier",
        "prettierd",
        "ruff",
        "stylua",
        "shfmt",
        "shellcheck",
        "sqlfluff",
        "markdownlint-cli2",
        "markdown-toc",
      })
      -- The Docker extra's hadolint binary endpoint is currently hanging on
      -- this machine. Keep Docker LSP/Treesitter support without making every
      -- startup race a package installer.
      opts.ensure_installed = vim.tbl_filter(function(name) return name ~= "hadolint" end, opts.ensure_installed)
    end,
  },

  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.dockerfile = nil
    end,
  },

  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft.python = { "ruff_format" }
      local web_filetypes = {
        "css", "graphql", "html", "javascript", "javascriptreact", "json", "jsonc",
        "markdown", "markdown.mdx", "scss", "typescript", "typescriptreact", "yaml",
      }
      for _, ft in ipairs(web_filetypes) do
        opts.formatters_by_ft[ft] = function(bufnr)
          local filename = vim.api.nvim_buf_get_name(bufnr)
          local biome = vim.fs.find({ "biome.json", "biome.jsonc" }, { path = filename, upward = true })[1]
          return biome and { "biome-check" } or { "prettier" }
        end
      end
      opts.formatters = opts.formatters or {}
      opts.formatters.ruff_format = { command = "ruff", args = { "format", "--stdin-filename", "$FILENAME", "-" }, stdin = true }
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    opts = function(_, opts)
      opts.select = {
        enable = true,
        lookahead = true,
        include_surrounding_whitespace = false,
        keymaps = {
          ["af"] = "@function.outer",
          ["if"] = "@function.inner",
          ["ac"] = "@class.outer",
          ["ic"] = "@class.inner",
          ["aa"] = "@parameter.outer",
          ["ia"] = "@parameter.inner",
          ["ao"] = "@block.outer",
          ["io"] = "@block.inner",
          ["al"] = "@loop.outer",
          ["il"] = "@loop.inner",
          ["ai"] = "@conditional.outer",
          ["ii"] = "@conditional.inner",
          ["a/"] = "@comment.outer",
        },
        selection_modes = {
          ["@function.outer"] = "V",
          ["@class.outer"] = "V",
          ["@block.outer"] = "V",
        },
      }
      return opts
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- The SQL parser's upstream download is unavailable on this machine.
      -- Keep SQL editing/Dadbod/SQLFluff enabled without retrying the download
      -- on every startup; install it later with :TSInstall sql when reachable.
      opts.ensure_installed = vim.tbl_filter(function(lang) return lang ~= "sql" end, opts.ensure_installed or {})
      for _, lang in ipairs({ "css", "scss" }) do
        if not vim.tbl_contains(opts.ensure_installed, lang) then table.insert(opts.ensure_installed, lang) end
      end
      return opts
    end,
  },

  {
    "nvim-neotest/neotest-jest",
    dependencies = { "nvim-neotest/neotest" },
  },
  {
    "marilari88/neotest-vitest",
    dependencies = { "nvim-neotest/neotest" },
  },
  {
    "nvim-neotest/neotest",
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      vim.list_extend(opts.adapters, {
        require("neotest-jest")({}),
        require("neotest-vitest")({}),
      })
      return opts
    end,
  },

  {
    "jay-babu/mason-nvim-dap.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.list_extend(opts.ensure_installed or {}, { "js-debug-adapter", "debugpy" })
    end,
  },

  {
    "folke/snacks.nvim",
    opts = {
      dashboard = { enabled = false },
      picker = {
        layout = { preset = "vertical", cycle = true },
        win = {
          input = { keys = { ["<C-j>"] = "list_down", ["<C-k>"] = "list_up" } },
        },
      },
    },
  },

  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>f", group = "find" },
        { "<leader>c", group = "code" },
        { "<leader>r", group = "run / tasks" },
        { "<leader>t", group = "tests / terminals" },
        { "<leader>d", group = "debug" },
        { "<leader>g", group = "git" },
        { "<leader>w", group = "web" },
        { "<leader>a", group = "AI sidecar" },
        { "<leader>p", group = "project / session" },
        { "<leader>x", group = "problems" },
        { "<leader>j", group = "Jupyter notebook" },
      },
    },
  },
}
