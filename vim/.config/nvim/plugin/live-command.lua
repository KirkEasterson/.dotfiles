local util = require("util")

vim.pack.add({
  "https://github.com/smjonas/live-command.nvim", -- TODO: use a stable version once there's a new release
}, { load = false })

local load = util.lazy("LazyLiveCommand", function()
  vim.cmd.packadd("live-command.nvim")

  require("live-command").setup({
    commands = {
      Norm = {
        cmd = "norm",
      },
    },
  })
end)

vim.api.nvim_create_autocmd({ "BufReadPre", "BufEnter" }, { once = true, callback = load })
