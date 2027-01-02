vim.pack.add({
  "https://github.com/SCJangra/table-nvim",
  "https://github.com/brianhuster/live-preview.nvim",
})

require("table-nvim").setup({
  mappings = false,
})

require("livepreview.config").set({
  sync_scroll = false,
})

-- spelling is managed with [typos-lsp](https://github.com/tekumara/typos-lsp)
vim.opt.spell = false

vim.g.markdown_fenced_languages =
  { "python", "javascript", "typescript", "html", "css", "bash", "vim", "go", "mermaid" }
vim.g.markdown_frontmatter = 1
vim.g.markdown_json_frontmatter = 1
vim.g.markdown_recommended_style = 0
vim.g.markdown_toml_frontmatter = 1

local function map(mode, lhs, rhs, opts)
  local options = vim.tbl_extend("force", { buffer = true, noremap = true, silent = true }, opts or {})
  vim.keymap.set(mode, lhs, rhs, options)
end

-- easier undos
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", "[", "[<c-g>u")
map("i", "!", "!<c-g>u")
map("i", "?", "?<c-g>u")

-- navigate over visual lines
map({ "n", "x" }, "j", "gj")
map({ "n", "x" }, "k", "gk")
map({ "n", "x" }, "0", "g0")
map({ "n", "x" }, "$", "g$")

-- formatting helpers
map("x", "<leader>b", "c**<C-r>\"**<Esc>", { desc = "Bold" })
map("x", "<leader>i", "c*<C-r>\"*<Esc>", { desc = "Italic" })
map("x", "<leader>s", "c~~<C-r>\"~~<Esc>", { desc = "Strikethrough" })
map("x", "<leader>d", "c`<C-r>\"`<Esc>", { desc = "Monospace" })
map("x", "<leader>l", "c[<C-r>\"]()<Esc>i", { desc = "Link" })

local function toggle_checkbox_line(lnum)
  local line = vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, false)[1]
  if line == nil then
    return
  end
  local new_line = line:gsub("^(%s*[-*+]%s+%[)([ xX])(%])", function(prefix, mark, suffix)
    return prefix .. (mark == " " and "x" or " ") .. suffix
  end)
  if new_line ~= line then
    vim.api.nvim_buf_set_lines(0, lnum - 1, lnum, false, { new_line })
  end
end

local function toggle_checkbox(first, last)
  local view = vim.fn.winsaveview()
  for lnum = first, last do
    toggle_checkbox_line(lnum)
  end
  vim.fn.winrestview(view)
end

map("n", "<leader>x", function()
  toggle_checkbox(vim.fn.line("."), vim.fn.line("."))
end, { desc = "Toggle checkbox" })
map("x", "<leader>x", function()
  toggle_checkbox(vim.fn.line("'<"), vim.fn.line("'>"))
end, { desc = "Toggle checkbox" })

-- idempotently set the heading level for a line
local function set_heading(level)
  local lnum = vim.fn.line(".")
  local col = vim.fn.col(".")
  local line = vim.api.nvim_get_current_line()

  local new_line
  if level == 0 then
    new_line = line:gsub("^(%s*)#+%s+", "%1")
  else
    local target = string.rep("#", level) .. " "
    if line:match("^%s*#+%s+") then -- if line starts with #
      new_line = line:gsub("^(%s*)#+%s+", "%1" .. target)
    else
      new_line = line:gsub("^(%s*)", "%1" .. target)
    end
  end
  vim.api.nvim_set_current_line(new_line)

  -- restore cursor with length difference (win_set_cursor col is 0-based)
  local diff = #new_line - #line
  vim.api.nvim_win_set_cursor(0, { lnum, math.max(0, col - 1 + diff) })
end

for level = 0, 6 do
  map("n", "<leader>" .. level, function()
    set_heading(level)
  end, { desc = "Heading level " .. level })
end

-- various implicit behavior when pressing <Enter>
local function smart_enter()
  local line = vim.api.nvim_get_current_line()

  -- clear empty entries
  if
    line:match("^%s*[-*+]%s*$") -- list item (dash or bullet)
    or line:match("^%s*[-*+]%s*%[[ xX]%]%s*$") -- checkbox
    or line:match("^%s*>%s*$") -- blockquote
    or line:match("^%s*%d+%.%s*$") -- numbered list
  then
    return "<C-o>0<C-o>D"

  -- add checkbox
  elseif line:match("^%s*[-*+]%s+%[[ xX]%]%s+.+") then
    local indent = line:match("^%s*")
    local bullet = line:match("^%s*([-*+])")
    return "<CR><C-o>0<C-o>D" .. indent .. bullet .. " [ ] "

  -- increment numbered lists
  elseif line:match("^%s*%d+%.%s+.+") then
    local indent = line:match("^%s*")
    local num = tonumber(line:match("^%s*(%d+)")) + 1
    return "<CR><C-o>0<C-o>D" .. indent .. num .. ". "

  -- default formatoptions
  else
    return "<CR>"
  end
end

map("i", "<CR>", smart_enter, { expr = true })
