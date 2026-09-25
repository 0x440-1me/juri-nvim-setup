return {
  {
    "patrickkoss/keyforge.nvim",
    lazy = false,
    build = "make build",
    opts = {
      -- Juri Training owns the practice key; use commands for the game so no
      -- existing LazyVim/Juri mapping is replaced.
      keybind = "",
      keybind_next_challenge = "",
      keybind_complete = "",
      keybind_skip = "",
      keybind_submit = "<CR>",
      keybind_cancel = "<Esc>",
      difficulty = "normal",
      game_speed = 1.0,
      starting_gold = 200,
      starting_health = 100,
      auto_build = true,
      challenge_timeout = 300,
    },
    config = function(_, opts)
      require("keyforge").setup(opts)
      require("juri.training").setup()
    end,
  },
}
