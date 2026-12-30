vim.lsp.log.set_level("WARN")
vim.lsp.codelens.enable(false)

vim.lsp.enable({
  "lua_ls",
  "omnisharp",
  "tinymist",
})

vim.lsp.config("*", {
  capabilities = {
    textDocument = {
      foldingRange = {
        dynamicRegistration = false,
        lineFoldingOnly = true,
      },
    },
  },
})
