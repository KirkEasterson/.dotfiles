---@type vim.lsp.Config
return {
  before_init = function(params)
    params.capabilities.experimental = nil
  end,
}
