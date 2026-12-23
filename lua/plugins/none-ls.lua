return {
  "nvimtools/none-ls.nvim",
  dependencies = {
    "nvimtools/none-ls-extras.nvim",
  },
  config = function()
    local null_ls = require("null-ls")

    -- only exists on the work machine; without --config-file mypy falls back to its own config discovery
    local fwaas_pyproject = vim.fn.expand("~/Corp-FWaaS/test/pyproject.toml")
    if vim.fn.filereadable(fwaas_pyproject) ~= 1 then
      fwaas_pyproject = nil
    end
    local mypy_args = { "--cache-dir", vim.fn.expand("~/.cache/mypy") } -- ← new cache location
    if fwaas_pyproject then
      vim.list_extend(mypy_args, { "--config-file", fwaas_pyproject })
    end

    null_ls.setup({
      temp_dir = vim.fn.expand("/tmp"),
      sources = {
        null_ls.builtins.formatting.stylua,
        -- null_ls.builtins.formatting.taplo,
        -- null_ls.builtins.formatting.tombi,
        -- null_ls.builtins.formatting.shfmt,
        null_ls.builtins.formatting.biome,
        null_ls.builtins.formatting.prettier.with({
          filetypes = { "css", "toml" },
        }),
        null_ls.builtins.formatting.yamlfix.with({
          extra_args = {
            "--config-file",
            vim.fn.expand("~/.config/nvim/lua/plugins/format_diagn/yamlfix.toml"),
          },
        }),
        null_ls.builtins.diagnostics.yamllint.with({
          extra_args = { "-c", vim.fn.expand("~/.config/nvim/lua/plugins/format_diagn/yamllint.yaml") },
        }),
        null_ls.builtins.diagnostics.mypy.with({
          filetypes = { "python" },
          extra_args = mypy_args,
        }),
        -- null_ls.builtins.formatting.tidy,
        require("none-ls.diagnostics.eslint"), -- requires none-ls-extras.nvim
      },
    })
  end,
}
