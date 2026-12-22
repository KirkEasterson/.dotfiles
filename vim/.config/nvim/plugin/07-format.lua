local util = require("util")

vim.pack.add({
  -- ALREADY LOADED DEPENDENCIES
  -- "https://github.com/williamboman/mason.nvim",

  { src = "https://github.com/stevearc/conform.nvim", version = vim.version.range("*") },
  "https://github.com/zapling/mason-conform.nvim",
}, { load = false })

local load = util.lazy("LazyFormat", function()
  vim.cmd.packadd("conform.nvim")
  vim.cmd.packadd("mason-conform.nvim")

  require("conform").setup({
    formatters_by_ft = {
      -- ocaml = { "ocamlformat" }, -- TODO: fix installation issues with this
      c = { "clang_format" },
      c_sharp = { "csharpier" },
      cpp = { "clang_format" },
      css = { "prettier" },
      go = { "gofumpt", "goimports" }, -- TODO: add "golines"
      hcl = { "hclfmt" },
      html = { "prettier" },
      javascript = { "prettierd", "prettier", "eslint_d" },
      javascriptreact = { "prettierd", "prettier", "eslint_d" },
      json = { "prettier" },
      ["json5"] = { "prettier" },
      jsonc = { "prettier" },
      lua = { "stylua" },
      markdown = { "prettier" },
      rego = { "opa_fmt" },
      python = { "black" },
      rust = { "rustfmt" },
      sh = { "shfmt" },
      sql = { "sqlfmt" },
      terraform = { "terraform" },
      ["terraform-vars"] = { "terraform" },
      tf = { "terraform" },
      typescript = { "biome", "biome-check", "biome-organize-imports" },
      typescriptreact = { "biome", "biome-check", "biome-organize-imports" },
      typst = { "typstyle", lsp_format = "prefer" },
      yaml = { "yamlfmt" },
      zig = { "zigfmt" },
      zsh = { "shfmt" },
    },
  })

  vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

  require("mason-conform").setup()
end)

-- load once a buffer is shown so `formatexpr` is always safe to evaluate
vim.api.nvim_create_autocmd({ "BufReadPre", "BufEnter" }, { once = true, callback = load })

vim.keymap.set({ "n", "x", "v" }, "<leader>oc", function()
  load()
  require("conform").format({
    lsp_fallback = true,
    async = true,
    timeout_ms = 1000,
  })
end, { desc = "Format" })
