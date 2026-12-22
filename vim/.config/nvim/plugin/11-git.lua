-- TODO: restart LSP when changing branch on neogit

vim.g.diffs = {
  integrations = {
    neogit = true,
    gitsigns = true,
  },
}

local util = require("util")

local group = vim.api.nvim_create_augroup("DiffviewSetup", { clear = true })
vim.api.nvim_create_autocmd("PackChanged", {
  group = group,
  desc = "Install jsregexp",
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "diffview" and (kind == "update" or kind == "install") then
      vim.cmd("make install_jsregexp")
    end
  end,
})

vim.pack.add({
  -- ALREADY LOADED DEPENDENCIES
  -- "https://github.com/folke/snacks.nvim",
  -- "https://github.com/echasnovski/mini.icons",
  -- "https://github.com/nvim-lua/plenary.nvim"

  "https://github.com/dlyongemallo/diffview-plus.nvim",
  "https://github.com/ruifm/gitlinker.nvim",
  { src = "https://github.com/lewis6991/gitsigns.nvim", version = vim.version.range("*") },
  -- { src = "https://github.com/kirkeasterson/neogit", version = "dev" },
  "https://github.com/NeogitOrg/neogit",
}, { load = false })

-- gitsigns + gitlinker: needed as soon as a buffer is shown (sign column, <leader>gy)
local load_git = util.lazy("LazyGit", function()
  vim.cmd.packadd("gitsigns.nvim")
  vim.cmd.packadd("gitlinker.nvim")

  require("gitlinker").setup({
    mappings = "<leader>gy",
    opts = {
      print_url = false,
      add_current_line_on_normal_mode = false,
    },
  })

  require("gitsigns").setup({
    trouble = false,
    attach_to_untracked = false,
    linehl = false,
    numhl = false,
    -- word_diff = true,
    update_debounce = 300,
    max_file_length = 10000,
    watch_gitdir = {
      follow_files = true,
    },

    signs = {
      add = { text = "┃" },
      change = { text = "┃" },
      changedelete = { text = "┃" },
      delete = { text = "┃" },
      topdelete = { text = "┃" },
      untracked = { text = "┃" },
    },

    signs_staged = {
      add = { text = "║" },
      change = { text = "║" },
      changedelete = { text = "║" },
      delete = { text = "║" },
      topdelete = { text = "║" },
    },

    current_line_blame = false,
    current_line_blame_opts = {
      delay = 10,
    },
    current_line_blame_formatter = function(name, blame_info)
      if blame_info.author == name then
        blame_info.author = "You"
      end

      local message = string.format(
        "%s  %s  %s",
        blame_info.author,
        os.date("%Y-%b-%d", blame_info.author_time),
        blame_info.summary
      )

      return { { "  " .. message, "GitSignsCurrentLineBlame" } }
    end,
  })

  vim.api.nvim_set_hl(0, "GitSignsAdd", { fg = "blue" })
  vim.api.nvim_set_hl(0, "GitSignsChange", { fg = "yellow" })
  vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "red" })
  vim.api.nvim_set_hl(0, "GitSignsTopDelete", { fg = "red" })
  vim.api.nvim_set_hl(0, "GitSignsChangeDelete", { fg = "magenta" })

  vim.keymap.set({ "n" }, "<leader>bt", function()
    require("gitsigns").toggle_current_line_blame()
  end, { desc = "Toggle line blame" })
  vim.keymap.set({ "n" }, "[c", function()
    require("gitsigns").nav_hunk("prev", { wrap = true, navigation_message = false, target = "all" })
  end, { desc = "Prev hunk" })
  vim.keymap.set({ "n" }, "]c", function()
    require("gitsigns").nav_hunk("next", { wrap = true, navigation_message = false, target = "all" })
  end, { desc = "Next hunk" })
  vim.keymap.set({ "n" }, "[C", function()
    require("gitsigns").nav_hunk("first", { navigation_message = false, target = "all" })
  end, { desc = "First hunk" })
  vim.keymap.set({ "n" }, "]C", function()
    require("gitsigns").nav_hunk("last", { navigation_message = false, target = "all" })
  end, { desc = "Last hunk" })
end)

-- neogit + diffview: only loaded when the git UI is actually opened
local load_git_ui = util.lazy("LazyGitUi", function()
  vim.cmd.packadd("diffview-plus.nvim")
  vim.cmd.packadd("neogit")

  require("diffview").setup({
    enhanced_diff_hl = true,
    use_icons = true,
    show_help_hints = false,
    view = {
      default = {
        winbar_info = true,
      },
      merge_tool = {
        winbar_info = true,
      },
      file_history = {
        winbar_info = true,
      },
    },
    file_panel = {
      win_config = {
        position = "bottom",
        height = 10,
      },
    },
    file_history_panel = {
      win_config = {
        position = "bottom",
        height = 10,
      },
    },
  })

  vim.api.nvim_create_augroup("neogit-additions", {})
  vim.api.nvim_create_autocmd("FileType", {
    group = "neogit-additions",
    pattern = "NeogitCommitMessage",
    command = "silent! set filetype=gitcommit",
  })

  require("neogit").setup({
    auto_show_console = false,
    console_timeout = 15 * 1000,
    disable_commit_confirmation = true,
    treesitter_diff_highlight = true,
    disable_hint = true,
    disable_insert_on_commit = false, -- start commits in insert mode
    prompt_amend_commit = false, -- no confirmation for already published commits
    process_spinner = true,
    graph_style = "unicode",
    use_per_project_settings = false,
    -- telescope_sorter = function()
    --   return require("telescope").extensions.fzf.native_fzf_sorter()
    -- end,
    signs = {
      -- { CLOSED, OPENED }
      hunk = { "", "" },
      item = { "", "" },
      section = { "", "" },
    },
    diff_viewer = "diffview",
    integrations = {
      snacks = true,
      diffview = true,
      fzf_lua = false,
      telescope = false,
      mini_pick = false,
      codediff = false,
    },
    hooks = {
      ["PreBranchCheckout"] = function()
        local neogit = require("neogit")
        local autosession = require("kirk.export.session")

        neogit.close()
        autosession.save_session()
        neogit.open()
      end,
    },
  })

  local neogit_group = vim.api.nvim_create_augroup("UserNeogitEvents", { clear = true })

  vim.api.nvim_create_autocmd({ "User" }, {
    desc = "Load session for checked out branch",
    pattern = "NeogitBranchCheckout",
    group = neogit_group,
    callback = function()
      local neogit = require("neogit")
      local autosession = require("kirk.export.session")
      neogit.close()
      autosession.load_session()
      neogit.open()
    end,
  })

  vim.api.nvim_create_autocmd({ "User" }, {
    desc = "Create new session for new branches",
    pattern = { "NeogitBranchCreate", "NeogitBranchRename" },
    group = neogit_group,
    callback = function()
      local neogit = require("neogit")
      local autosession = require("kirk.export.session")
      neogit.close()
      autosession.save_session()
      neogit.open()
    end,
  })

  vim.api.nvim_create_autocmd({ "User" }, {
    desc = "Load session for existing worktree",
    pattern = { "NeogitWorktreeGoto" },
    group = neogit_group,
    callback = function()
      local neogit = require("neogit")
      local autosession = require("kirk.export.session")

      neogit.close()
      autosession.load_session()
      neogit.open()
    end,
  })

  vim.api.nvim_create_autocmd({ "User" }, {
    desc = "Create new session for new worktrees",
    pattern = { "NeogitWorktreeCreate" },
    group = neogit_group,
    callback = function()
      local neogit = require("neogit")
      local autosession = require("kirk.export.session")

      neogit.close()
      autosession.save_session()
      neogit.open()
    end,
  })
end)

--- toggle diffview views
--- @param open_view function function to open the view
local function toggle_view(open_view)
  if next(require("diffview.lib").views) == nil then
    open_view()
  else
    require("diffview").close()
  end
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufEnter" }, { once = true, callback = load_git })

vim.keymap.set({ "n" }, "<leader>dvo", function()
  load_git_ui()
  toggle_view(function()
    require("diffview").open({
      require("util").git_default_branch(),
      "--untracked-files=no",
    })
  end)
end, { desc = "Toggle diff view" })
vim.keymap.set({ "n" }, "<leader>dvh", function()
  load_git_ui()
  toggle_view(function()
    vim.cmd.DiffviewFileHistory("%")
  end)
end, { desc = "Diff view file history" })
vim.keymap.set({ "n" }, "<leader>dvH", function()
  load_git_ui()
  toggle_view(function()
    require("diffview").file_history(nil, {})
  end)
end, { desc = "Diff view branch history" })

vim.keymap.set({ "n" }, "<leader>gg", function()
  load_git_ui()
  -- TODO: make this toggle neogit
  require("neogit").open()
end, { desc = "Neogit" })
