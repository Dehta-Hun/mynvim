-- nvim-treesitter "main" branch: setup() only accepts install_dir, highlighting is
-- started by Neovim itself (see :h treesitter-highlight), indentation via indentexpr
return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    branch = "main",
    build = ":TSUpdate",
    ---@class TSConfig
    opts = {
      ensure_installed = {
        "astro",
        "bash",
        "c",
        "cpp",
        "css",
        "diff",
        "go",
        "gomod",
        "gowork",
        "gosum",
        "graphql",
        "html",
        "javascript",
        "jsdoc",
        "json",
        "json5",
        "lua",
        "luadoc",
        "luap",
        "markdown",
        "markdown_inline",
        "python",
        "query",
        "regex",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "yaml",
        "ruby",
      },
    },
    config = function(_, opts)
      -- install the curated list in the background (async, non-blocking)
      require("nvim-treesitter").install(opts.ensure_installed)

      -- languages the registry can actually provide. get_lang() falls back to the
      -- filetype name itself (NvimTree, qf, harpoon, ...), which must never reach
      -- start()/install() or treesitter warns "skipping unsupported language".
      local installable = {}
      for _, lang in ipairs(require("nvim-treesitter.config").get_available()) do
        installable[lang] = true
      end

      local pending = {} -- don't fire a second install for the same parser
      local function try_start(bufnr, lang, attempt)
        if not vim.api.nvim_buf_is_valid(bufnr) then
          return
        end
        if pcall(vim.treesitter.start, bufnr, lang) then
          return
        end
        if attempt < 10 then
          -- parser still downloading: check again once a second
          vim.defer_fn(function()
            try_start(bufnr, lang, attempt + 1)
          end, 1000)
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang or not installable[lang] then
            return
          end
          -- start() is the source of truth: language.add() alone can succeed for
          -- languages whose parser is not actually installed
          if pcall(vim.treesitter.start, args.buf, lang) then
            return
          end
          -- parser missing: install async (no UI blocking), start when it lands
          if not pending[lang] then
            pending[lang] = true
            pcall(require("nvim-treesitter").install, lang)
            try_start(args.buf, lang, 0)
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "BufRead",
    dependencies = "nvim-treesitter/nvim-treesitter",
    opts = {
      multiwindow = true,
      max_lines = 3,
      multiline_threshold = 1,
    },
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    keys = {
      {
        "af",
        function()
          require("nvim-treesitter-textobjects.select").select_textobject("@function.outer", "textobjects")
        end,
        desc = "Select outer function",
        mode = { "x", "o" },
      },
      {
        "if",
        function()
          require("nvim-treesitter-textobjects.select").select_textobject("@function.inner", "textobjects")
        end,
        desc = "Select inner function",
        mode = { "x", "o" },
      },
      {
        "ac",
        function()
          require("nvim-treesitter-textobjects.select").select_textobject("@class.outer", "textobjects")
        end,
        desc = "Select outer class",
        mode = { "x", "o" },
      },
      {
        "ic",
        function()
          require("nvim-treesitter-textobjects.select").select_textobject("@class.inner", "textobjects")
        end,
        desc = "Select inner class",
        mode = { "x", "o" },
      },
      {
        "as",
        function()
          require("nvim-treesitter-textobjects.select").select_textobject("@local.scope", "locals")
        end,
        desc = "Select local scope",
        mode = { "x", "o" },
      },
    },
    ---@module "nvim-treesitter-textobjects"
    opts = { multiwindow = true },
  },
}
