---@type vim.lsp.Config
return {
  -- override nvim-lspconfig settings enabling codelens
  before_init = function(params)
    params.capabilities.experimental = nil
  end,
}
