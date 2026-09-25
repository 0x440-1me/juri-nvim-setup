return {
  {
    "GCBallesteros/jupytext.nvim",
    lazy = false,
    config = function()
      require("jupytext").setup({
        style = "hydrogen",
        output_extension = "auto",
      })
    end,
  },
  {
    "3rd/image.nvim",
    build = false,
    opts = {
      backend = "kitty",
      processor = "magick_cli",
      integrations = {},
      max_width = 100,
      max_height = 12,
      max_height_window_percentage = math.huge,
      max_width_window_percentage = math.huge,
      window_overlap_clear_enabled = true,
      window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "snacks_notif", "" },
    },
  },
  {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    lazy = false,
    dependencies = { "3rd/image.nvim" },
    build = ":UpdateRemotePlugins",
    init = function()
      vim.g.molten_image_provider = "image.nvim"
      vim.g.molten_auto_open_output = false
      vim.g.molten_auto_image_popup = false
      vim.g.molten_virt_text_output = true
      vim.g.molten_virt_lines_off_by_1 = true
      vim.g.molten_wrap_output = true
      vim.g.molten_virt_text_max_lines = 12
      vim.g.molten_output_win_max_height = 20
      vim.g.molten_output_win_max_width = 120
      vim.g.molten_output_show_more = true
      vim.g.molten_output_win_hide_on_leave = true
      vim.g.molten_output_crop_border = true
      vim.g.molten_auto_open_html_in_browser = false
    end,
    config = function()
      require("juri.notebook").setup()
    end,
  },
}
