vim.pack.add({
  "https://github.com/Tsuzat/NeoSolarized.nvim",
})

require("NeoSolarized").setup({
  terminal_colors = false,
  on_highlights = function(highlights)
    -- this theme overrides values in completion.lua, so we must override the overrides
    highlights.Pmenu = {
      bg = "#222222",
      fg = "#ffffff",
    }
    highlights.PmenuSel = {
      bg = "#555555",
      fg = "#ffffff",
    }
    highlights.WinSeparator = {
      fg = "#AAAAAA",
      bg = "none",
      bold = true,
    }
  end,
})

vim.cmd.colorscheme("NeoSolarized")

local util = require("util")

vim.pack.add({
  { src = "https://github.com/nvim-mini/mini.icons", version = vim.version.range("*") },
  "https://github.com/NvChad/nvim-colorizer.lua",
  { src = "https://github.com/lukas-reineke/indent-blankline.nvim", version = vim.version.range("*") },
}, { load = false })

local load_extras = util.lazy("LazyThemeExtras", function()
  vim.cmd.packadd("mini.icons")
  vim.cmd.packadd("nvim-colorizer.lua")
  vim.cmd.packadd("indent-blankline.nvim")

  local mini_icons = require("mini.icons")
  mini_icons.setup()
  mini_icons.mock_nvim_web_devicons()

  require("colorizer").setup({
    debounce_ms = 100,
    lazy_load = true,
    user_default_options = {
      RGB = true, -- #f0f
      RRGGBB = true, -- #ff00ff
      names = false, -- Magenta
      RRGGBBAA = true, -- #ff00ffff
      rgb_fn = true, -- rgb(255, 0, 255) and rgba(255, 0, 255, 0.75)
      hsl_fn = false, -- hsl(300, 100%, 50%) and hsla(300, 100%, 50%, 0.75)
      mode = "background",
    },
  })

  require("ibl").setup({
    debounce = 50,
    indent = {
      char = "▏",
      tab_char = "▏",
      smart_indent_cap = true,
      repeat_linebreak = true, -- requires > nvim 0.10
    },
    whitespace = {
      remove_blankline_trail = false,
    },
    scope = {
      enabled = false,
      char = "▍",
      show_start = true,
      show_end = true,
    },
    exclude = {
      filetypes = {
        "NvimTree",
        "checkhealth",
        "dashboard",
        "gitcommit",
        "help",
        "lspinfo",
        "man",
        "neogitstatus",
      },
    },
  })
end)

-- load once a buffer is shown; BufReadPre fires before FileType for the
-- initial buffer, BufEnter covers bare `nvim` with no file
vim.api.nvim_create_autocmd({ "BufReadPre", "BufEnter" }, { once = true, callback = load_extras })
