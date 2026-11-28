local ns_id = vim.api.nvim_create_namespace("FlashUndo")
vim.api.nvim_set_hl(0, "FlashUndo", {
  bg = "#888888",
  fg = "#000000",
  default = true,
})

--- whether an undo/redo command is currently running
local pending = false
--- { start_row, start_col, end_row, end_col } of the changed region,
--- accumulated during undo/redo
local flash

--- Callback for nvim_buf_attach. While an undo/redo is running (`pending`),
--- unions the inserted (new) changed regions into `flash`. Pure removals are
--- skipped: the removed text no longer exists, so flashing its old range would
--- highlight lines that were not touched.
---@param _ string event name, always "bytes"
---@param _ integer buffer id
---@param _ integer b:changedtick
---@param srow integer start row of the change (0-based)
---@param scol integer start col of the change (0-based, in bytes)
---@param _ integer byte offset of the change from the start of the buffer
---@param orow integer old end row, as an offset from the start row
---@param ocol integer old end col (offset from the start col when orow == 0)
---@param _ integer old end byte length
---@param nrow integer new end row, as an offset from the start row
---@param ncol integer new end col (offset from the start col when nrow == 0)
---@param _ integer new end byte length
local function on_bytes(_, _, _, srow, scol, _, orow, ocol, _, nrow, ncol, _)
  if not pending then
    return
  end

  --- Converts an on_bytes end position into an absolute (row, col) position
  ---@param erow integer end row offset from the start row
  ---@param ecol integer end col (relative to the start col when erow == 0)
  ---@return integer row absolute 0-based row of the end position
  ---@return integer col absolute 0-based byte col of the end position
  local function abs_end(erow, ecol)
    if erow == 0 then
      return srow, scol + ecol
    end
    return srow + erow, ecol
  end

  local new_r, new_c = abs_end(nrow, ncol)
  -- when text was only removed, the removed text no longer exists in the
  -- buffer, so flashing its old range would highlight lines that were not
  -- touched: skip it and only flash text that was inserted/restored
  if nrow == 0 and ncol == 0 then
    return
  end
  -- first inserted change of this undo/redo: start a new flash region
  if not flash then
    flash = { srow, scol, new_r, new_c }
    return
  end
  -- this change starts before the current region: move the start up
  if srow < flash[1] or (srow == flash[1] and scol < flash[2]) then
    flash[1], flash[2] = srow, scol
  end
  -- this change ends after the current region: move the end down
  if new_r > flash[3] or (new_r == flash[3] and new_c > flash[4]) then
    flash[3], flash[4] = new_r, new_c
  end
end

--- buffers that already have the on_bytes callback attached (weak keys, so
--- wiped buffers are not kept alive)
local attached = setmetatable({}, { __mode = "k" })

--- Attaches the on_bytes callback to a buffer, once per buffer
---@param bufnr integer buffer to attach to
local function attach(bufnr)
  if attached[bufnr] or not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end
  vim.api.nvim_buf_attach(bufnr, false, { on_bytes = on_bytes })
  attached[bufnr] = true
end

--- Highlights the given region with the FlashUndo group
---@param bufnr integer buffer to highlight in
---@param srow integer start row (0-based)
---@param scol integer start col (0-based, in bytes)
---@param erow integer end row (0-based)
---@param ecol integer end col (0-based, in bytes, exclusive)
local function flash_region(bufnr, srow, scol, erow, ecol)
  -- clamp to the buffer
  local line_count = vim.api.nvim_buf_line_count(bufnr)
  if erow >= line_count then
    erow = line_count - 1
    ecol = math.huge -- flash to the end of the line
  end
  if srow > erow then
    -- the start was past the end of the buffer too: flash the last line
    srow, scol = erow, 0
  end
  local line = vim.api.nvim_buf_get_lines(bufnr, erow, erow + 1, false)[1] or ""
  if ecol > #line then
    -- clamp to the end of the actual text: don't highlight the empty space
    -- past the end of the line
    ecol = #line
  end
  if srow == erow and scol >= ecol then
    -- nothing left after clamping: flash at least the last char
    scol = math.max(0, ecol - 1)
  end
  vim.api.nvim_buf_set_extmark(bufnr, ns_id, srow, scol, {
    end_row = erow,
    end_col = ecol,
    hl_group = "FlashUndo",
    priority = 200,
  })
  vim.defer_fn(function()
    if vim.api.nvim_buf_is_valid(bufnr) then
      vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
    end
  end, 100)
end

--- Runs an undo/redo command and flashes the region it changed
---@param cmd string vim command to run, e.g. "silent! normal! u"
local function highlight_undo(cmd)
  local bufnr = vim.api.nvim_get_current_buf()
  attach(bufnr)

  flash = nil
  pending = true
  pcall(vim.cmd, cmd)
  pending = false

  if flash then
    flash_region(bufnr, flash[1], flash[2], flash[3], flash[4])
  end
end

vim.keymap.set("n", "u", function()
  local count = vim.v.count > 0 and vim.v.count or 1
  highlight_undo("silent! normal! " .. count .. "u")
end, { silent = true })

vim.keymap.set("n", "<C-r>", function()
  local count = vim.v.count > 0 and vim.v.count or 1
  highlight_undo("silent! normal! " .. count .. vim.api.nvim_replace_termcodes("<C-r>", true, true, true))
end, { silent = true })
