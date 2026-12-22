vim.pack.add({
  -- ALREADY LOADED DEPENDENCIES
  -- "https://github.com/lewis6991/gitsigns.nvim"

  "https://github.com/luukvbaal/statuscol.nvim",
})

local builtin = require("statuscol.builtin")
require("statuscol").setup({
  setopt = true,
  relculright = true,
  bt_ignore = { "terminal" },
  ft_ignore = {
    "NeogitStatus",
    "NvimTree",
    "dashboard",
    "help",
    "mason",
    "scratch",
    "term",
  },
  segments = {
    { -- marks
      sign = {
        namespace = { "UserMarksSignColumn" },
        name = { ".*" },
        maxwidth = 2,
        colwidth = 1,
        auto = true,
      },
    },
    { -- diagnostics
      sign = {
        namespace = { "diagnostic" },
        maxwidth = 1,
        colwidth = 1,
        auto = false,
      },
      click = "v:lua.ScSa",
    },
    { -- testing
      sign = {
        namespace = { "neotest" },
        name = { ".*" },
        maxwidth = 1,
        colwidth = 1,
        auto = true,
      },
    },
    { -- debugging
      sign = {
        namespace = { "dap" },
        maxwidth = 1,
        colwidth = 1,
        auto = true,
      },
    },
    { -- line numbers
      text = { builtin.lnumfunc },
      click = "v:lua.ScLa",
    },
    { -- fold
      text = { " ", builtin.foldfunc },
      click = "v:lua.ScFa",
      sign = { foldclosed = true },
      hl = "FoldColumn",
    },
    { -- git signs
      hl = "GitSigns",
      sign = {
        wrap = true,
        maxwidth = 1,
        colwidth = 1,
        fillchar = "┃",
        fillcharhl = "",
        namespace = { "gitsign" },
      },
    },
  },
})

local util = require("util")

vim.pack.add({
  { src = "https://github.com/kevinhwang91/promise-async", version = vim.version.range("*") },
  { src = "https://github.com/kevinhwang91/nvim-ufo", version = vim.version.range("*") },
}, { load = false })

local load_ufo = util.lazy("LazyUfo", function()
  vim.cmd.packadd("promise-async")
  vim.cmd.packadd("nvim-ufo")

  vim.api.nvim_set_hl(0, "FoldColumn", { fg = "#888888" })

  require("ufo").setup({
    provider_selector = function(bufnr, filetype, buftype)
      return { "lsp" }
    end,
  })
end)

vim.api.nvim_create_autocmd({ "BufReadPre", "BufEnter" }, { once = true, callback = load_ufo })
