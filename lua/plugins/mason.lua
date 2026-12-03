return {
  {
    "mason-org/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        automatic_enable = false,
        ensure_installed = {
          "basedpyright",
          "ruff",
          "ansiblels",
          "ts_ls",
          "lemminx",
          "html",
          "dockerls",
          "docker_compose_language_service",
          "jsonls",
          "lua_ls",
          "gopls",
          -- "shuck" is not in mason (cargo install shuck-cli), so it stays out
        },
      })
    end,
  },
}
