local util = require("util")

vim.pack.add({
  "https://github.com/aserowy/tmux.nvim",
  "https://github.com/sindrets/winshift.nvim",
}, { load = false })

-- window navigation plugins are only loaded on first use
local load = util.lazy("LazyWinControl", function()
  vim.cmd.packadd("tmux.nvim")
  vim.cmd.packadd("winshift.nvim")

  require("tmux").setup({
    copy_sync = {
      enable = false,
    },
    resize = {
      resize_step_x = 8,
      resize_step_y = 4,
    },
  })

  require("winshift").setup()
end)

vim.keymap.set({ "n" }, "<C-h>", function()
  load()
  require("tmux").move_left()
end, { desc = "Move focus left" })
vim.keymap.set({ "n" }, "<C-j>", function()
  load()
  require("tmux").move_bottom()
end, { desc = "Move focus down" })
vim.keymap.set({ "n" }, "<C-k>", function()
  load()
  require("tmux").move_top()
end, { desc = "Move focus up" })
vim.keymap.set({ "n" }, "<C-l>", function()
  load()
  require("tmux").move_right()
end, { desc = "Move focus right" })

vim.keymap.set({ "n" }, "<M-h>", function()
  load()
  require("tmux").resize_left()
end, { desc = "Resize left" })
vim.keymap.set({ "n" }, "<M-j>", function()
  load()
  require("tmux").resize_bottom()
end, { desc = "Resize down" })
vim.keymap.set({ "n" }, "<M-k>", function()
  load()
  require("tmux").resize_top()
end, { desc = "Resize up" })
vim.keymap.set({ "n" }, "<M-l>", function()
  load()
  require("tmux").resize_right()
end, { desc = "Resize right" })

vim.keymap.set({ "n" }, "<C-S-h>", function()
  load()
  require("winshift").cmd_winshift("left")
end, { desc = "Move window left" })
vim.keymap.set({ "n" }, "<C-S-j>", function()
  load()
  require("winshift").cmd_winshift("down")
end, { desc = "Move window down" })
vim.keymap.set({ "n" }, "<C-S-k>", function()
  load()
  require("winshift").cmd_winshift("up")
end, { desc = "Move window up" })
vim.keymap.set({ "n" }, "<C-S-l>", function()
  load()
  require("winshift").cmd_winshift("right")
end, { desc = "Move window right" })
