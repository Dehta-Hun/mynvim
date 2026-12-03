local base = require("plugins.addons.easypick_base")

return {
  "axkirillov/easypick.nvim",
  lazy = true,
  cmd = "Easypick",
  keys = {
    {
      -- detection runs on every press (cheap git calls), so the diff base follows
      -- branch switches within a session; see lua/plugins/addons/easypick_base.lua
      "<leader>fc",
      function()
        base.open_changed_files()
      end,
      desc = "Git: files changed since the branch point",
    },
  },
  config = function()
    base.setup_pickers()
  end,
}
