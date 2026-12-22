local trailing_space_group = vim.api.nvim_create_augroup("TrailingSpace", {})
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  desc = "Remove trailing space",
  group = trailing_space_group,
  pattern = { "*" },
  callback = function()
    if vim.bo.filetype == "markdown" then
      return -- trailing space in md is a newline
    end
    if not not vim.g.started_by_firenvim then
      return -- it will save on keypress, so this autocmd is annoying
    end
    if vim.api.nvim_buf_line_count(0) > 10000 then
      return
    end

    -- 'substitute' will move the cursor, so we save the position to restore it.
    -- this causes the cursor to flash, which isn't ideal, but it's unavoidable
    -- and not that big of a deal.
    local pre_pos = vim.api.nvim_win_get_cursor(0)
    vim.cmd([[%s/\s\+$//e]])
    vim.api.nvim_win_set_cursor(0, pre_pos)
  end,
})
vim.api.nvim_create_autocmd({ "InsertEnter" }, {
  desc = "Remove trailing space character for insert mode",
  group = trailing_space_group,
  pattern = { "*" },
  -- command = "set listchars-=trail:·",
  callback = function()
    vim.opt.listchars:remove("trail")
  end,
})
vim.api.nvim_create_autocmd({ "InsertLeave" }, {
  desc = "Enable trailing space character for non-insert mode",
  group = trailing_space_group,
  pattern = { "*" },
  -- command = "set listchars+=trail:·",
  callback = function()
    vim.opt.listchars:append({
      trail = "·",
    })
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight yanked text",
  group = vim.api.nvim_create_augroup("HighlightYank", { clear = true }),
  pattern = "*",
  callback = function()
    vim.hl.hl_op({ higroup = "IncSearch", timeout = 100 })
  end,
})

-- terminal
-- inspired by:
--  - https://github.com/catgoose/nvim/blob/30a0af45401aefc305afabc600d093037f5c9894/lua/config/autocmd.lua#L93
local terminal_group = vim.api.nvim_create_augroup("TerminalLocalOptions", {})
vim.api.nvim_create_autocmd({ "TermOpen" }, {
  group = terminal_group,
  pattern = { "*" },
  desc = "Set terminal mappings",
  callback = function(event)
    -- ignore output panels
    local wininfo = vim.api.nvim_buf_get_name(0)
    if wininfo == nil or wininfo == "" then
      return
    end
    local ignore = {
      "Neotest Output Panel",
    }
    for _, v in pairs(ignore) do
      if string.find(wininfo, v) then
        return
      end
    end

    -- remove vim things
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.cursorline = false
    vim.opt_local.signcolumn = "no"
    vim.opt_local.statuscolumn = ""

    -- allow ctrl+vimkeys in terminal mode
    local code_term_esc = vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, true, true)
    for _, key in ipairs({ "h", "j", "k", "l" }) do
      vim.keymap.set("t", "<C-" .. key .. ">", function()
        local code_dir = vim.api.nvim_replace_termcodes("<C-" .. key .. ">", true, true, true)
        vim.api.nvim_feedkeys(code_term_esc .. code_dir, "t", true)
      end, { noremap = true })
    end

    if vim.bo.filetype == "" then
      vim.api.nvim_set_option_value("filetype", "terminal", { buf = event.bufnr })
      -- TODO: what is this?
      -- if vim.g.catgoose_terminal_enable_startinsert == 1 then
      vim.cmd.startinsert()
      -- end
    end
  end,
})
vim.api.nvim_create_autocmd({ "WinEnter" }, {
  group = terminal_group,
  pattern = { "*" },
  callback = function()
    -- ignore non-terminal windows
    if vim.bo.filetype ~= "terminal" then
      return
    end

    -- -- TODO: what is this?
    -- if not vim.g.catgoose_terminal_enable_startinsert then
    --   return
    -- end

    vim.cmd.startinsert()
  end,
})

local reload_file_group = vim.api.nvim_create_augroup("ReloadFile", {})
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  desc = "Auto load file changes when focus or buffer is entered",
  group = reload_file_group,
  pattern = "*",
  command = "if &buftype == \"nofile\" | checktime | endif",
})

vim.api.nvim_create_autocmd("FileChangedShellPost", {
  desc = "Actions when the file is changed outside of Neovim",
  group = reload_file_group,
  callback = function()
    vim.notify("File changed, reloading the buffer", vim.log.levels.WARN)
  end,
})

vim.api.nvim_create_autocmd("QuickFixCmdPost", {
  desc = "Automatically open quickfix list",
  group = vim.api.nvim_create_augroup("AutoOpenQuickfix", { clear = true }),
  pattern = { "[^l]*" },
  command = "cwindow",
})

vim.api.nvim_create_autocmd({ "QuickFixCmdPost" }, {
  desc = "Automatically open location list",
  group = vim.api.nvim_create_augroup("LocationList", {}),
  pattern = "l*",
  command = "lopen",
})

vim.api.nvim_create_autocmd("BufReadPost", {
  desc = "Goto last location in newly opened buffer",
  group = vim.api.nvim_create_augroup("BufferSettings", { clear = true }),
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, "\"")
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

local makeprg_group = vim.api.nvim_create_augroup("MakePrg", {})
vim.api.nvim_create_autocmd("User", {
  desc = "Set makeprg",
  group = makeprg_group,
  once = true,
  pattern = { "*" },
  callback = function()
    -- these are set in order of priority
    local makeprgs = {
      { marker = "Makefile", cmd = "make" },
      { marker = "go.mod", cmd = "go build" },
      { marker = "build.zig", cmd = "zig build" },
      { marker = "Cargo.toml", cmd = "cargo build" },
      { marker = "package.json", cmd = "npm run" },
    }
    local current_dir = vim.fn.expand("%:p:h")
    local stopdir = vim.fs.root(current_dir, ".git") or vim.uv.os_homedir()
    for _, item in ipairs(makeprgs) do
      local found = vim.fs.find(item.marker, {
        path = current_dir,
        upward = true,
        stop = stopdir,
      })
      if #found > 0 then
        vim.o.makeprg = item.cmd
        break
      end
    end
  end,
})
