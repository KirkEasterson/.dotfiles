local uname = vim.uv.os_uname()

_G.OS = uname.sysname
_G.IS_MAC = OS == "Darwin"
_G.IS_LINUX = OS == "Linux"
_G.IS_WINDOWS = OS:find("Windows") and true or false
_G.IS_WSL = IS_LINUX and uname.release:find("Microsoft") and true or false

_G.IS_WAYLAND = true

local M = {}

--- helper function for vim.keymap.set
---@param mode string|table vim mode
---@param lhs string binding
---@param rhs string|function action
---@param opts table|nil options
function M.map(mode, lhs, rhs, opts)
  local options = { noremap = true, silent = true }
  if opts then
    options = vim.tbl_extend("force", options, opts)
  end
  vim.keymap.set(mode, lhs, rhs, options)
end

--- helper function for vim.keymap.del
---@param mode string|table vim mode
---@param lhs string binding
function M.unmap(mode, lhs)
  vim.keymap.del(mode, lhs)
end

--- returns "master", "main", or nil
---@return string?
function M.git_default_branch()
  local handle = io.popen("git default-branch")
  if handle == nil then
    return nil
  end

  local result = handle:read("*a")
  if result == nil then
    return nil
  end

  handle:close()
  return result
end

--- Register `fn` to run exactly once: either when the `User` autocmd
--- `pattern` fires, or when the returned function is called directly
--- (e.g. from a keymap). Combine with `vim.pack.add(specs, { load = false })`
--- and `vim.cmd.packadd()` inside `fn` to lazy-load plugins.
--- @param pattern string unique lazy-load pattern, e.g. "LazyLoadDap"
--- @param fn fun() function to run once
--- @return fun() run idempotent load function
function M.lazy(pattern, fn)
  local loaded = false
  local function run()
    if loaded then
      return
    end
    loaded = true
    fn()
  end
  vim.api.nvim_create_autocmd("User", { pattern = pattern, once = true, callback = run })
  return run
end

function M._winbar_raw()
  local file_path = vim.api.nvim_eval_statusline(vim.fn.expand("%:."):gsub("/", "  "), { use_winbar = true }).str
  local modified = vim.api.nvim_eval_statusline("%M", { use_winbar = true }).str == "+" and "()" or ""
  return "%#WinBarPath#" .. file_path .. "%*" .. " %#WinBarModified#" .. modified .. "%*"
end

local winbar_cache = setmetatable({}, { __mode = "k" })
function M.winbar()
  local buf = vim.api.nvim_get_current_buf()
  local name = vim.api.nvim_buf_get_name(buf)
  local cwd = vim.uv.cwd()
  local modified = vim.bo[buf].modified
  local cached = winbar_cache[buf]
  if not cached or cached.name ~= name or cached.cwd ~= cwd or cached.modified ~= modified then
    cached = { name = name, cwd = cwd, modified = modified, str = M._winbar_raw() }
    winbar_cache[buf] = cached
  end
  return cached.str
end

return M
