local util = require("util")

local group = vim.api.nvim_create_augroup("LuasnipSetup", { clear = true })
vim.api.nvim_create_autocmd("PackChanged", {
  group = group,
  desc = "Build luasnip",
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "LuaSnip" and (kind == "update" or kind == "install") then
      vim.cmd("make install_jsregexp")
    end
  end,
})

vim.pack.add({
  -- lua completion
  { src = "https://github.com/folke/lazydev.nvim", version = vim.version.range("*") },
  "https://github.com/Bilal2453/luvit-meta",
  "https://github.com/gonstoll/wezterm-types",

  -- snippets
  "https://github.com/rafamadriz/friendly-snippets",
  { src = "https://github.com/L3MON4D3/LuaSnip", version = vim.version.range("*") },
}, { load = false })

-- lazydev only matters when editing lua files
local load_lazydev = util.lazy("LazyLazydev", function()
  vim.cmd.packadd("lazydev.nvim")
  vim.cmd.packadd("luvit-meta")
  vim.cmd.packadd("wezterm-types")

  require("lazydev").setup({
    library = {
      { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      { path = "wezterm-types", mods = { "wezterm" } },
      { path = "nvim-dap-ui" },
    },
  })
end)
vim.api.nvim_create_autocmd("FileType", { pattern = "lua", once = true, callback = load_lazydev })

-- snippets are only used in insert mode
local load_snippets = util.lazy("LazySnippets", function()
  vim.cmd.packadd("LuaSnip")
  vim.cmd.packadd("friendly-snippets")

  require("luasnip").setup()
  require("luasnip.loaders.from_vscode").lazy_load()

  -- disable default snippet bindings
  vim.keymap.del({ "s", "i" }, "<Tab>")
  vim.keymap.del({ "s", "i" }, "<S-Tab>")

  local ls = require("luasnip")
  vim.keymap.set({ "i" }, "<C-t>", function()
    ls.expand()
  end, { desc = "Snippet - expand" })

  vim.keymap.set({ "i", "s" }, "<C-j>", function()
    ls.jump(1)
  end, { desc = "Snippet - next" })
  vim.keymap.set({ "i", "s" }, "<C-k>", function()
    ls.jump(-1)
  end, { desc = "Snippet - prev" })

  vim.keymap.set({ "i", "s" }, "<C-S-j>", function()
    if ls.choice_active() then
      ls.change_choice(1)
    end
  end, { desc = "Snippet - next choice" })
  vim.keymap.set({ "i", "s" }, "<C-S-k>", function()
    if ls.choice_active() then
      ls.change_choice(-1)
    end
  end, { desc = "Snippet - prev choice" })
end)
vim.api.nvim_create_autocmd("InsertEnter", { once = true, callback = load_snippets })
