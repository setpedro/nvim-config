require("nvchad.configs.lspconfig").defaults()

local lspconfig = require "lspconfig"
local null_ls = require "null-ls"
local nvlsp = require "nvchad.configs.lspconfig"

local servers = { "html", "cssls", "ts_ls", "rust_analyzer", "clangd", "lua_ls" }

for _, lsp in ipairs(servers) do
  lspconfig[lsp].setup {
    on_attach = nvlsp.on_attach,
    on_init = nvlsp.on_init,
    capabilities = nvlsp.capabilities,
  }
end


lspconfig.lua_ls.setup {
  on_attach = nvlsp.on_attach,
  on_init = nvlsp.on_init,
  capabilities = nvlsp.capabilities,
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
    },
  },
}

lspconfig.tailwindcss.setup {
  on_attach = nvlsp.on_attach,
  capabilities = nvlsp.capabilities,
  settings = {
    tailwindCSS = {
      experimental = {
        classRegex = {
          { "tw`([^`]*)", "tw=\"([^\"]*)", "tw={\"([^\"]*)", "tw\\.\\w+`([^`]*)", "className=\"([^\"]*)" },
        },
      },
    },
  },
  filetypes = { "html", "css", "scss", "javascript", "javascriptreact", "typescript", "typescriptreact", "svelte" },
}

null_ls.setup({
  sources = {
    null_ls.builtins.formatting.prettier.with({
      command = "prettier",
      prefer_local = "node_modules/.bin",
      filetypes = { "javascript", "typescript", "css", "html", "json", "scss", "vue", "svelte" },
    }),
  },
  on_attach = function(client, bufnr)
    if client.supports_method("textDocument/formatting") then
      vim.api.nvim_buf_set_keymap(bufnr, "n", "<leader>f", "<cmd>lua vim.lsp.buf.format({ async = true })<CR>",
        { noremap = true, silent = true })

      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = bufnr,
        callback = function()
          vim.notify("Formatting buffer with Prettier")
          vim.lsp.buf.format({
            async = false,
            timeout_ms = 5000,
          })
        end,
      })
    end
  end,
  debug = true,
})

vim.cmd [[
   augroup LspFormatting
     autocmd!
     autocmd BufWritePre * lua vim.lsp.buf.format({ async = false })
   augroup END
 ]]
