vim.pack.add({
  { src = "https://github.com/williamboman/mason.nvim", version = vim.version.range("*") },
})

require("mason").setup({
  log_level = vim.log.levels.WARN,
  ui = {
    border = "rounded",
    icons = {
      package_installed = "✓",
      package_pending = "➜",
      package_uninstalled = "✗",
    },
  },
})
