local util = require("util")

vim.pack.add({
  { src = "https://github.com/codethread/qmk.nvim", version = vim.version.range("*") },
}, { load = false })

local load = util.lazy("LazyQmk", function()
  vim.cmd.packadd("qmk.nvim")

  require("qmk").setup({
    name = "chocofi",
    variant = "zmk",
    comment_preview = {
      position = "top",
      keymap_overrides = {
        ["&none"] = "",
        ["&trans"] = "…",
      },
      symbols = {
        space = " ",
        horz = "─",
        vert = "│",
        tl = "┌",
        tm = "┬",
        tr = "┐",
        ml = "├",
        mm = "┼",
        mr = "┤",
        bl = "└",
        bm = "┴",
        br = "┘",
      },
    },
    layout = {
      "x x x x x x _ _ _ x x x x x x",
      "x x x x x x _ _ _ x x x x x x",
      "x x x x x x _ _ _ x x x x x x",
      "_ _ _ _ x x x _ x x x _ _ _ _",
    },
  })
end)

vim.api.nvim_create_autocmd({ "BufReadPre", "BufEnter" }, { once = true, callback = load })
