local util = require("util")

vim.pack.add({
  -- ALREADY LOADED DEPENDENCIES
  -- "https://github.com/echasnovski/mini.icons",

  { src = "https://github.com/nvim-tree/nvim-tree.lua", version = vim.version.range("*") },
}, { load = false })

-- the file tree is only loaded when toggled
local load = util.lazy("LazyTree", function()
  vim.cmd.packadd("nvim-tree.lua")

  require("nvim-tree").setup({
    on_attach = function(bufnr)
      local api = require("nvim-tree.api")
      local function opts(desc)
        return {
          desc = "nvim-tree: " .. desc,
          buf = bufnr,
          noremap = true,
          silent = true,
          nowait = true,
        }
      end

      api.map.on_attach.default(bufnr)
      vim.keymap.set("n", "<C-s>", api.node.open.horizontal, opts("Open: Horizontal Split"))
      vim.keymap.set("n", "[d", api.node.navigate.diagnostics.prev, opts("Prev Diagnostic"))
      vim.keymap.set("n", "]d", api.node.navigate.diagnostics.next, opts("Next Diagnostic"))
    end,
    sort_by = "case_sensitive",
    sync_root_with_cwd = true,
    respect_buf_cwd = true,
    update_focused_file = {
      enable = true,
      update_root = {
        enable = true,
      },
    },
    view = {
      adaptive_size = false,
      side = "right",
      signcolumn = "auto",
      number = false,
      relativenumber = false,
    },
    renderer = {
      add_trailing = true,
      highlight_git = "all",
      highlight_modified = "all",
      icons = {
        git_placement = "after",
        modified_placement = "after",
        show = {
          folder_arrow = false,
        },
      },
      indent_markers = {
        enable = true,
        icons = {
          corner = "└",
          edge = "│",
          item = "├",
          bottom = "─",
          none = " ",
        },
      },
    },
    diagnostics = {
      enable = true,
      show_on_dirs = true,
    },
    git = {
      ignore = false,
    },
    actions = {
      change_dir = {
        enable = false,
      },
    },
    notify = {
      threshold = vim.log.levels.WARN,
    },
  })
end)

vim.keymap.set({ "n" }, "<leader>e", function()
  load()
  require("nvim-tree.api").tree.toggle()
end, { desc = "File tree" })
