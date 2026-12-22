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

local function read_file(path)
  local f = io.open(path, "r")
  if f == nil then
    return nil
  end
  local content = f:read("*a")
  f:close()
  return content
end

local branch_cache = { dir = nil, branch = nil, valid = false }

--- Get the current git branch by reading .git/HEAD directly,
--- without spawning a `git` subprocess. Result is cached per directory.
--- @param dir string? directory to start from, defaults to cwd
--- @return string? branch name, "" for detached HEAD, nil if not in a git repo
function M.git_branch(dir)
  dir = dir or vim.uv.cwd()
  if branch_cache.valid and branch_cache.dir == dir then
    return branch_cache.branch
  end

  local branch
  -- walk up to find the repo root, like `git rev-parse` does
  local d = dir
  while true do
    local git_path = vim.fs.joinpath(d, ".git")
    local stat = vim.uv.fs_stat(git_path)
    if stat then
      local head_path
      if stat.type == "directory" then
        head_path = vim.fs.joinpath(git_path, "HEAD")
      elseif stat.type == "file" then
        -- worktree/submodule: .git is a "gitdir: <path>" pointer
        local content = read_file(git_path)
        local gitdir = content and content:match("^gitdir:%s*(.-)%s*$")
        if gitdir then
          head_path = vim.fs.joinpath(gitdir, "HEAD")
        end
      end
      if head_path then
        local head = read_file(head_path)
        branch = (head and head:match("^ref:%s*refs/heads/(.-)%s*$")) or "" -- "" = detached HEAD
      end
      break
    end
    local parent = vim.fs.dirname(d)
    if parent == d then
      break -- reached the filesystem root, not a git repo
    end
    d = parent
  end

  branch_cache = { dir = dir, branch = branch, valid = true }
  return branch
end

-- invalidate the branch cache when the cwd or the git HEAD changes
vim.api.nvim_create_autocmd("DirChanged", {
  callback = function()
    branch_cache.valid = false
  end,
})
vim.api.nvim_create_autocmd("User", {
  pattern = "GitSignsUpdate",
  callback = function()
    branch_cache.valid = false
  end,
})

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
