local util = require("util")

vim.pack.add({
  -- ALREADY LOADED DEPENDENCIES
  -- "https://github.com/williamboman/mason.nvim",

  "https://github.com/mfussenegger/nvim-lint",
  "https://github.com/rshkarin/mason-nvim-lint", -- TODO: use a version
}, { load = false })

local load = util.lazy("LazyLint", function()
  vim.cmd.packadd("nvim-lint")
  vim.cmd.packadd("mason-nvim-lint")

  require("lint").linters_by_ft = {
    cpp = { "cpplint" },
    css = { "stylelint" },
    gitcommit = { "commitlint", "codespell" },
    go = { "golangcilint" },
    javascript = { "eslint_d" },
    javascriptreact = { "eslint_d" },
    json = { "jsonlint" },
    lua = { "luacheck" },
    make = { "checkmake" },
    -- markdown = { "markdownlint", "vale" },
    markdown = { "markdownlint" },
    python = { "pylint" },
    svelte = { "eslint_d" },
    terraform = { "tflint" },
    ["terraform-vars"] = { "tflint" },
    tf = { "tflint" },
    typescript = { "eslint_d" },
    typescriptreact = { "eslint_d" },
    yaml = { "yamllint" },
    ["yaml.ansible"] = { "ansible_lint" },
  }

  require("mason-nvim-lint").setup({
    ensure_installed = {
      "actionlint",
      "ansible_lint",
      "checkmake",
      "cmakelint",
      "codespell",
      "commitlint",
      "cpplint",
      "editorconfig-checker",
      "eslint_d",
      "gitlint",
      "jsonlint",
      "luacheck",
      "markdownlint",
      "pylint",
      "shellcheck",
      "stylelint",
      "terraform",
      "vale",
      "yamllint",
    },
  })
end)

vim.api.nvim_create_autocmd({
  "BufEnter",
  "BufReadPost",
  "BufWritePost",
  "FocusGained",
  "InsertLeave",
  "TextChanged",
}, {
  group = vim.api.nvim_create_augroup("lint", {
    clear = true,
  }),
  callback = function()
    load()
    require("lint").try_lint()
  end,
  desc = "Lint",
})
