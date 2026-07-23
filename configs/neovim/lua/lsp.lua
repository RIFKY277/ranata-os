-- Ranata OS — LSP Configuration
-- Mason auto-installs LSP servers, treesitter parsers, formatters, linters

local lspconfig = require("lspconfig")
local mason = require("mason")
local mason_lspconfig = require("mason-lspconfig")
local cmp = require("cmp")
local cmp_lsp = require("cmp_nvim_lsp")

-- Mason: install tools
mason.setup({
  ui = { border = "rounded" },
  ensure_installed = {
    -- LSP servers
    "rust-analyzer", "gopls", "pyright", "lua-language-server",
    "clangd", "bash-language-server", "json-lsp", "yamlls",
    "marksman", "html-lsp", "css-lsp", "ts-ls",
    -- Formatters
    "stylua", "shfmt", "prettier", "rustfmt",
    -- Linters
    "shellcheck", "eslint-lsp",
    -- Debuggers
    "debugpy", "codelldb",
  },
})

-- Mason-LSP: bridge
mason_lspconfig.setup({
  ensure_installed = { "rust_analyzer", "gopls", "pyright", "lua_ls", "clangd" },
  automatic_installation = true,
})

-- Completion
cmp.setup({
  snippet = {
    expand = function(args) require("luasnip").lsp_expand(args.body) end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
    ["<C-f>"] = cmp.mapping.scroll_docs(4),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-e>"] = cmp.mapping.abort(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "path" },
  }),
  window = {
    completion = cmp.config.window.bordered(),
    documentation = cmp.config.window.bordered(),
  },
})

-- LSP capabilities
local capabilities = cmp_lsp.default_capabilities()

-- LSP on-attach
local on_attach = function(client, bufnr)
  local opts = { buffer = bufnr, remap = false }
  vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
  vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
  vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
  vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
  vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
  vim.keymap.set("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, opts)
end

-- Configure each LSP
lspconfig.rust_analyzer.setup({
  on_attach = on_attach, capabilities = capabilities,
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
      cargo = { allFeatures = true },
      procMacro = { enable = true },
    },
  },
})

lspconfig.gopls.setup({ on_attach = on_attach, capabilities = capabilities })

lspconfig.pyright.setup({
  on_attach = on_attach, capabilities = capabilities,
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "basic",
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
      },
    },
  },
})

lspconfig.lua_ls.setup({
  on_attach = on_attach, capabilities = capabilities,
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = { library = vim.api.nvim_get_runtime_file("", true) },
    },
  },
})

lspconfig.clangd.setup({
  on_attach = on_attach, capabilities = capabilities,
  cmd = { "clangd", "--background-index", "--clang-tidy", "--completion-style=detailed" },
})

lspconfig.bashls.setup({ on_attach = on_attach, capabilities = capabilities })
lspconfig.jsonls.setup({ on_attach = on_attach, capabilities = capabilities })
lspconfig.yamlls.setup({ on_attach = on_attach, capabilities = capabilities })
lspconfig.ts_ls.setup({ on_attach = on_attach, capabilities = capabilities })
lspconfig.html.setup({ on_attach = on_attach, capabilities = capabilities })
lspconfig.cssls.setup({ on_attach = on_attach, capabilities = capabilities })