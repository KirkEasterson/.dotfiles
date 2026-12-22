local util = require("util")

vim.pack.add({
  -- ALREADY LOADED DEPENDENCIES
  -- "https://github.com/folke/ts-comments.nvim",
  -- "https://github.com/nvim-treesitter/nvim-treesitter",
  -- "https://github.com/nvim-lua/plenary.nvim",
  -- "https://github.com/JoosepAlviste/nvim-ts-context-commentstring"

  { src = "https://github.com/numToStr/Comment.nvim", version = vim.version.range("*") },
  { src = "https://github.com/danymat/neogen", version = vim.version.range("*") },
  { src = "https://github.com/folke/todo-comments.nvim", version = vim.version.range("*") },
}, { load = false })

local load = util.lazy("LazyComment", function()
  -- Comment.nvim's pre_hook needs ts-context-commentstring
  vim.api.nvim_exec_autocmds("User", { pattern = "LazyTsExtras" })

  vim.cmd.packadd("Comment.nvim")
  vim.cmd.packadd("neogen")
  vim.cmd.packadd("todo-comments.nvim")

  require("Comment").setup({
    pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
  })

  require("todo-comments").setup({
    signs = false,
  })

  require("neogen").setup()
end)

vim.api.nvim_create_autocmd({ "BufReadPre", "BufEnter" }, { once = true, callback = load })

vim.keymap.set({ "n" }, "<leader>ng", function()
  load()
  require("neogen").generate()
end, { desc = "Generate docs" })
