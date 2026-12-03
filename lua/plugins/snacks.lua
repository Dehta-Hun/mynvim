return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  keys = {
    -- replaces nvterm: floating terminal toggle, same geometry as the old nvterm float
    {
      "<A-i>",
      function()
        Snacks.terminal(nil, {
          win = { position = "float", width = 0.5, height = 0.3, row = 0.3, col = 0.25, border = "single" },
        })
      end,
      mode = { "n", "t", "v", "x" },
      desc = "Toggle float terminal",
    },
  },
  ---@type snacks.Config
  opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
    animate = { enabled = true },
    input = { enabled = true },
    bigfile = { enabled = false },
    dashboard = { enabled = false },
    explorer = { enabled = false },
    indent = { enabled = false },
    picker = { enabled = false },
    notifier = { enabled = false },
    quickfile = { enabled = false },
    scope = { enabled = false },
    scroll = { enabled = false },
    statuscolumn = { enabled = false },
    words = { enabled = false },
  },
}
