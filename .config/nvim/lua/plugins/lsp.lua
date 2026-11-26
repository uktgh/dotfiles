-- lua/plugins/lsp.lua
-- Neovim 0.12: LSP, completion, snippets
-- Languages: Rust, Python, Java, C/C++

-- Language servers (installed by mason, configured below)
local servers = {
  rust_analyzer = {
    settings = {
      ["rust-analyzer"] = {
        check = { command = "clippy" },
        cargo = { allFeatures = true },
      },
    },
  },
  pyright = {
    settings = {
      python = { analysis = { typeCheckingMode = "basic" } },
    },
  },
  jdtls = {},
  clangd = {
    cmd = {
      "clangd",
      "--background-index",
      "--clang-tidy",
      "--header-insertion=iwyu",
      "--completion-style=detailed",
    },
  },
}

return {
  ---------------------------------------------------------------------------
  -- Completion
  ---------------------------------------------------------------------------
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      -- Tab: accept / jump snippet, <C-space>: menu and docs toggle
      keymap = { preset = "super-tab" },

      appearance = { nerd_font_variant = "mono" },

      completion = {
        ghost_text = { enabled = true },
        list = { selection = { preselect = true, auto_insert = false } },

        -- Icon | label + detail | kind + source
        menu = {
          border = "rounded",
          draw = {
            treesitter = { "lsp" },
            columns = {
              { "kind_icon" },
              { "label", "label_description", gap = 1 },
              { "kind", "source_name", gap = 1 },
            },
          },
        },

        -- Documentation next to the selected item
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 150,
          window = { border = "rounded", max_width = 90, max_height = 25 },
        },
      },

      signature = { enabled = true, window = { border = "rounded" } },

      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },

  ---------------------------------------------------------------------------
  -- Mason
  ---------------------------------------------------------------------------
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    opts = { ui = { border = "rounded" } },
  },

  ---------------------------------------------------------------------------
  -- LSP
  ---------------------------------------------------------------------------
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "saghen/blink.cmp",
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
    },
    config = function()
      -- Shared settings
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      -- Per-server settings
      for name, config in pairs(servers) do
        vim.lsp.config(name, config)
      end

      -- Install and enable servers
      require("mason-lspconfig").setup({
        ensure_installed = vim.tbl_keys(servers),
        automatic_enable = true,
      })

      -- UI
      vim.o.winborder = "rounded"
      vim.diagnostic.config({
        virtual_text = true,
        severity_sort = true,
        float = { border = "rounded", source = true },
      })

      -- Keymaps (only in buffers with an attached LSP)
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
        callback = function(ev)
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = "LSP: " .. desc })
          end

          map("Rd", vim.lsp.buf.hover, "Read documentation")
          map("gd", vim.lsp.buf.definition, "Definition")
          map("gD", vim.lsp.buf.declaration, "Declaration")
          map("gi", vim.lsp.buf.implementation, "Implementation")
          map("gr", vim.lsp.buf.references, "References")
          map("<leader>rn", vim.lsp.buf.rename, "Rename")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("<leader>f", function() vim.lsp.buf.format({ async = true }) end, "Format")
          map("<leader>e", vim.diagnostic.open_float, "Line diagnostics")

          vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
        end,
      })
    end,
  },
}
