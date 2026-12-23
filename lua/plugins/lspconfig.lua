return {
  "neovim/nvim-lspconfig",
  dependencies = {
    { "antosha417/nvim-lsp-file-operations", config = true },
  },
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lspconfig = vim.lsp.config
    local capabilities = require("cmp_nvim_lsp").default_capabilities()
    capabilities.textDocument.onTypeFormatting = { dynamicRegistration = true }
    vim.lsp.on_type_formatting.enable()

    --lsp keybinds
    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, {})
    vim.keymap.set("n", "K", vim.lsp.buf.hover)
    vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename, {})
    vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, {})
    vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, {})
    vim.keymap.set("n", "gq", vim.lsp.buf.format, {})

    lspconfig["jedi_language_server"] = {
      capabilities = capabilities,
    }
    lspconfig["basedpyright"] = {
      capabilities = capabilities,
      settings = {
        basedpyright = {
          disableOrganizeImports = true,
          -- disableLanguageServices = true,
          analysis = {
            typeCheckingMode = "off",
            diagnosticMode = "openFilesOnly",
            autoImportCompletions = true,
            -- useLibraryCodeForTypes = true,
            -- autoFormatStrings = false,
            -- inlayHints = {
            --   variableTypes = true,
            --   useLibraryCodeForTypes = true,
            --   callArgumentNames = true,
            --   callArgumentNamesMatching = true,
            --   functionReturnTypes = true,
            --   genericTypes = false,
            --   reportUnknownParameterType = true,
            -- },
          },
        },
      },
    }

    local html_capabilities = require("cmp_nvim_lsp").default_capabilities()
    html_capabilities.textDocument.completion.completionItem.snippetSupport = true
    lspconfig["html"] = {
      capabilities = html_capabilities,
    }

    lspconfig["bashls"] = {
      capabilities = capabilities,
      filetypes = { "bash", "sh", "zsh" },
      settings = {
        bashIde = {
          globPattern = "*@(.sh|.inc|.bash|.zsh|.command)",
        },
      },
    }
    lspconfig["shfmt"] = {
      capabilities = capabilities,
      filetypes = { "bash", "sh", "zsh" },
      settings = {
        bashIde = {
          globPattern = "*@(.sh|.inc|.bash|.zsh|.command)",
        },
      },
    }

    lspconfig["jsonls"] = {
      capabilities = capabilities,
      settings = {
        json = {
          schemas = require("schemastore").json.schemas({}),
          validate = { enable = true },
        },
      },
    }

    lspconfig["lua_ls"] = {
      capabilities = capabilities,
      settings = {
        Lua = {
          diagnostics = { globals = { "vim" } },
        },
      },
    }

    -- format-on-save for python files under Corp-FWaaS (see on_attach below)
    local ruff_format_augroup = vim.api.nvim_create_augroup("ruff-format-on-save", { clear = false })

    -- only exists on the work machine; nil makes ruff fall back to its own config discovery
    local fwaas_pyproject = vim.fn.expand("~/Corp-FWaaS/test/pyproject.toml")
    if vim.fn.filereadable(fwaas_pyproject) ~= 1 then
      fwaas_pyproject = nil
    end

    lspconfig["ruff"] = {
      init_options = {
        settings = {
          configuration = fwaas_pyproject,
          args = {},
          lint = {
            enable = true,
            preview = true,
          },
        },
      },
      capabilities = vim.tbl_deep_extend("force", capabilities, {
        general = {
          positionEncodings = { "utf-16" },
        },
      }),

      on_attach = function(client, bufnr)
        local root = ""
        if client.config and type(client.config.root_dir) == "string" then
          root = client.config.root_dir
        end

        -- no supports_method() check here on purpose: ruff registers its formatting
        -- capability ~100ms after attaching, so it is still false for the first python
        -- buffer opened in a session. vim.lsp.buf.format() re-checks the capability
        -- at save time instead and no-ops if ruff is not ready yet.
        if root:match("Corp%-FWaaS") then
          vim.api.nvim_clear_autocmds({ group = ruff_format_augroup, buffer = bufnr }) -- dedupe on :LspRestart
          vim.api.nvim_create_autocmd("BufWritePre", {
            group = ruff_format_augroup,
            buffer = bufnr,
            callback = function()
              vim.lsp.buf.format()
            end,
          })
        end
      end,
    }

    vim.lsp.enable({
      "basedpyright",
      -- "jedi_language_server",
      "ruff",
      "ansiblels",
      "ts_ls",
      "lemminx",
      "html",
      "docker_compose_language_service",
      "dockerls",
      -- "bashls",
      "shfmt",
      "jsonls",
      "lua_ls",
      "gopls",
    })

    vim.diagnostic.config({
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = " ",
          [vim.diagnostic.severity.WARN] = " ",
          [vim.diagnostic.severity.INFO] = " ",
          [vim.diagnostic.severity.HINT] = " ",
        },
        numhl = {
          [vim.diagnostic.severity.ERROR] = "Error",
          [vim.diagnostic.severity.WARN] = "Warn",
          [vim.diagnostic.severity.HINT] = "Hint",
          [vim.diagnostic.severity.INFO] = "Info",
        },
      },
    })
  end,
}
