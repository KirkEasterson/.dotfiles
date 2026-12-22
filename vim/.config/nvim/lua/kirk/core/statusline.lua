local util = require("util")

local mode_hls = {
  normal = { bg = "#0000ff", fg = "#ffffff" },
  insert = { bg = "#00ff00", fg = "#000000" },
  visual = { bg = "#ff00ff", fg = "#ffffff" },
  replace = { bg = "#ff0000", fg = "#ffffff" },
  misc = { bg = "#f0f0f0", fg = "#000000" },
}

local modes = {
  ["n"] = { label = "NORMAL", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },
  ["niI"] = { label = "NORMAL", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },
  ["niR"] = { label = "NORMAL", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },
  ["niV"] = { label = "NORMAL", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },
  ["nt"] = { label = "NORMAL", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },
  ["ntT"] = { label = "NORMAL", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },

  ["no"] = { label = "O-PENDING", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },
  ["nov"] = { label = "O-PENDING", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },
  ["noV"] = { label = "O-PENDING", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },
  ["no\22"] = { label = "O-PENDING", bg = mode_hls.normal.bg, fg = mode_hls.normal.fg },

  ["v"] = { label = "VISUAL", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },
  ["vs"] = { label = "VISUAL", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },
  ["V"] = { label = "V-LINE", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },
  ["Vs"] = { label = "V-LINE", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },
  ["\22"] = { label = "V-BLOCK", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },
  ["\22s"] = { label = "V-BLOCK", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },

  ["s"] = { label = "SELECT", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },
  ["S"] = { label = "S-LINE", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },
  ["\19"] = { label = "S-BLOCK", bg = mode_hls.visual.bg, fg = mode_hls.visual.fg },

  ["i"] = { label = "INSERT", bg = mode_hls.insert.bg, fg = mode_hls.insert.fg },
  ["ic"] = { label = "INSERT", bg = mode_hls.insert.bg, fg = mode_hls.insert.fg },
  ["ix"] = { label = "INSERT", bg = mode_hls.insert.bg, fg = mode_hls.insert.fg },

  ["r"] = { label = "REPLACE", bg = mode_hls.replace.bg, fg = mode_hls.replace.fg },
  ["R"] = { label = "REPLACE", bg = mode_hls.replace.bg, fg = mode_hls.replace.fg },
  ["Rc"] = { label = "REPLACE", bg = mode_hls.replace.bg, fg = mode_hls.replace.fg },
  ["Rx"] = { label = "REPLACE", bg = mode_hls.replace.bg, fg = mode_hls.replace.fg },
  ["Rv"] = { label = "V-REPLACE", bg = mode_hls.replace.bg, fg = mode_hls.replace.fg },
  ["Rvc"] = { label = "V-REPLACE", bg = mode_hls.replace.bg, fg = mode_hls.replace.fg },
  ["Rvx"] = { label = "V-REPLACE", bg = mode_hls.replace.bg, fg = mode_hls.replace.fg },

  ["c"] = { label = "COMMAND", bg = mode_hls.misc.bg, fg = mode_hls.misc.fg },
  ["cv"] = { label = "EX", bg = mode_hls.misc.bg, fg = mode_hls.misc.fg },
  ["ce"] = { label = "EX", bg = mode_hls.misc.bg, fg = mode_hls.misc.fg },
  ["rm"] = { label = "MORE", bg = mode_hls.misc.bg, fg = mode_hls.misc.fg },
  ["r?"] = { label = "CONFIRM", bg = mode_hls.misc.bg, fg = mode_hls.misc.fg },
  ["!"] = { label = "SHELL", bg = mode_hls.misc.bg, fg = mode_hls.misc.fg },
  ["t"] = { label = "TERMINAL", bg = mode_hls.misc.bg, fg = mode_hls.misc.fg },
}

local last_mode_label = nil
local mode = function()
  local current_mode = vim.api.nvim_get_mode().mode
  local mode_info = modes[current_mode]
  if mode_info == nil then
    return current_mode
  end

  if mode_info.label ~= last_mode_label then
    last_mode_label = mode_info.label
    vim.api.nvim_set_hl(0, "StatusMode", { fg = mode_info.fg, bg = mode_info.bg, bold = true })
  end

  return string.format(" %s ", mode_info.label):upper() .. "%#Normal#"
end

vim.api.nvim_set_hl(0, "Filename", { fg = "#ffffff", bg = "#000000" })
local function filename()
  local fname = vim.fn.expand("%:t")
  if fname == "" then
    return ""
  end
  return "%#Filename#" .. fname .. "%#Normal#"
end

vim.api.nvim_set_hl(0, "GitBranch", { fg = "#888888", bg = "#000000" })
local vcs = function()
  local git_info = vim.b.gitsigns_status_dict
  local branch_name = vim.b.gitsigns_head
  if branch_name == nil or branch_name == "" then
    -- buffers without a file: gitsigns isn't attached, read .git/HEAD directly
    branch_name = util.git_branch() or ""
  end
  if branch_name == "" and git_info == nil then
    return ""
  end
  if #branch_name > 30 then
    branch_name = branch_name:sub(1, 29) .. "…"
  end

  local branch = branch_name ~= "" and ("%#GitBranch# " .. branch_name .. " ") or ""
  local added = git_info and git_info.added and git_info.added ~= 0 and ("%#GitSignsAdd#+" .. git_info.added .. " ")
    or ""
  local changed = git_info
      and git_info.changed
      and git_info.changed ~= 0
      and ("%#GitSignsChange#~" .. git_info.changed .. " ")
    or ""
  local removed = git_info
      and git_info.removed
      and git_info.removed ~= 0
      and ("%#GitSignsDelete#-" .. git_info.removed .. " ")
    or ""
  return table.concat({
    branch,
    added,
    changed,
    removed,
    "%#Normal#",
  })
end

local severity_keys = {
  [vim.diagnostic.severity.ERROR] = "errors",
  [vim.diagnostic.severity.WARN] = "warnings",
  [vim.diagnostic.severity.INFO] = "info",
  [vim.diagnostic.severity.HINT] = "hints",
}
local diag_counts = { errors = 0, warnings = 0, info = 0, hints = 0 }

local function refresh_diag_counts(buf)
  buf = buf or 0
  for k in pairs(diag_counts) do
    diag_counts[k] = 0
  end
  -- single pass instead of four filtered vim.diagnostic.get() calls
  for _, d in ipairs(vim.diagnostic.get(buf)) do
    local key = severity_keys[d.severity]
    if key then
      diag_counts[key] = diag_counts[key] + 1
    end
  end
end

local lsp = function()
  local errors = ""
  local warnings = ""
  local hints = ""
  local info = ""

  if diag_counts.errors ~= 0 then
    errors = " %#LspDiagnosticsSignError# " .. diag_counts.errors
  end
  if diag_counts.warnings ~= 0 then
    warnings = " %#LspDiagnosticsSignWarning# " .. diag_counts.warnings
  end
  if diag_counts.hints ~= 0 then
    hints = " %#LspDiagnosticsSignHint# " .. diag_counts.hints
  end
  if diag_counts.info ~= 0 then
    info = " %#LspDiagnosticsSignInformation# " .. diag_counts.info
  end

  return errors .. warnings .. hints .. info .. "%#Normal#"
end

local macroinfo = function()
  local reg = vim.fn.reg_recording()
  if reg == "" then
    return ""
  end
  return "recording @" .. reg
end

local lineinfo = function()
  return " %P %l:%c "
end

Statusline = {}

Statusline.active = function()
  return table.concat({
    "%#StatusMode#",
    mode(),
    " ",
    filename(),
    " ",
    vcs(),
    "%=%#StatusLineExtra#",
    macroinfo(),
    lsp(),
    lineinfo(),
  })
end

function Statusline.inactive()
  return "%F"
end

local group = vim.api.nvim_create_augroup("Statusline", { clear = true })

-- -- uncomment if not using `laststatus = 3`
-- vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
--   group = group,
--   desc = "Activate statusline on focus",
--   callback = function()
--     vim.opt_local.statusline = "%!v:lua.Statusline.active()"
--   end,
-- })
--
-- vim.api.nvim_create_autocmd({ "WinLeave", "BufLeave" }, {
--   group = group,
--   desc = "Deactivate statusline when unfocused",
--   callback = function()
--     vim.opt_local.statusline = "%!v:lua.Statusline.inactive()"
--   end,
-- })

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "GitSignsUpdate",
  command = "redrawstatus",
})

vim.api.nvim_create_autocmd({ "DiagnosticChanged", "BufEnter" }, {
  group = group,
  desc = "Refresh cached diagnostic counts and redraw statusline",
  callback = function(ev)
    refresh_diag_counts(ev.buf)
    if ev.buf == vim.api.nvim_get_current_buf() then
      vim.cmd("redrawstatus")
    end
  end,
})

vim.o.statusline = "%!v:lua.Statusline.active()"
vim.o.showmode = false -- its already in statusline
