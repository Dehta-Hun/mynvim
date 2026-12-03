return {
  "ThePrimeagen/harpoon",
  lazy = false,
  branch = "harpoon2",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  config = function()
    local harpoon = require("harpoon")
    harpoon:setup({
      settings = {
        save_on_toggle = true,
        sync_on_ui_close = true,
      },
    })

    -- When nvim is started on a directory (`nvim some/dir`) the only window is
    -- nvim-tree's, and after the harpoon menu closes that window is focused. The
    -- default select() then puts the chosen file into the tree window and nvim-tree
    -- reacts by reopening itself in a new window. Make sure a regular window is
    -- focused before handing over to the default select().
    local function is_tree_win(win)
      return vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "NvimTree"
    end

    local function regular_win()
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if not is_tree_win(win) and vim.api.nvim_win_get_config(win).relative == "" then
          return win
        end
      end
    end

    local default_select = harpoon.config.default.select
    harpoon.config.default.select = function(list_item, list, options)
      local scratch
      if list_item and is_tree_win(vim.api.nvim_get_current_win()) then
        local target = regular_win()
        if target then
          vim.api.nvim_set_current_win(target)
        else
          -- the tree is the only window: split a regular one off to its right.
          -- The scratch buffer is unlisted and removed again, so nothing is left
          -- behind when the file replaces it in this window.
          scratch = vim.api.nvim_create_buf(false, true)
          vim.api.nvim_open_win(scratch, true, {
            win = vim.api.nvim_get_current_win(),
            vertical = true,
            split = "right",
          })
          -- give the tree back its configured width (cosmetic: must not block opening the file)
          pcall(require("nvim-tree.api").tree.resize)
        end
      end
      default_select(list_item, list, options)
      if scratch and #vim.fn.win_findbuf(scratch) == 0 then
        pcall(vim.api.nvim_buf_delete, scratch, { force = true })
      end
    end

    -- Second source of the same "[No Name]" buffer: harpoon's close_menu() deletes the
    -- menu buffer while its floating window is still open. Neovim then has to show
    -- another buffer in that window and, when the session was started on a directory,
    -- no regular file buffer is loaded yet, so it creates a new listed empty one. The
    -- window is closed right after, but the empty buffer stays. Closing the window
    -- first avoids that. Same bookkeeping as the original, only the order differs.
    local ui = harpoon.ui
    ui.close_menu = function(self)
      if self.closing then
        return
      end
      self.closing = true
      if self.win_id ~= nil and vim.api.nvim_win_is_valid(self.win_id) then
        vim.api.nvim_win_close(self.win_id, true)
      end
      if self.bufnr ~= nil and vim.api.nvim_buf_is_valid(self.bufnr) then
        vim.api.nvim_buf_delete(self.bufnr, { force = true })
      end
      self.active_list = nil
      self.win_id = nil
      self.bufnr = nil
      self.closing = false
    end

    vim.keymap.set("n", "<leader>ha", function()
      harpoon:list():add()
    end)
    vim.keymap.set("n", "<leader>hh", function()
      harpoon.ui:toggle_quick_menu(harpoon:list())
    end)
  end,
}
