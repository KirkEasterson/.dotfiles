local util = require("util")

local group = vim.api.nvim_create_augroup("Json5Setup", { clear = true })
vim.api.nvim_create_autocmd("PackChanged", {
  group = group,
  desc = "Build json5 parser",
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "lua-json5" and (kind == "update" or kind == "install") then
      local dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "pack", "core", "opt", "lua-json5")
      if vim.fn.has("win32") == 1 then
        vim.system({ "powershell ./install.ps1" }, { cwd = dir })
      else
        vim.system({ "./install.sh" }, { cwd = dir })
      end
    end
  end,
})

vim.pack.add({
  -- ALREADY LOADED DEPENDENCIES
  -- "https://github.com/nvim-treesitter/nvim-treesitter",
  -- "https://github.com/williamboman/mason.nvim",

  "https://github.com/leoluz/nvim-dap-go",
  { src = "https://github.com/mfussenegger/nvim-dap", version = vim.version.range("*") },
  { src = "https://github.com/jay-babu/mason-nvim-dap.nvim", version = vim.version.range("*") },
  { src = "https://github.com/nvim-neotest/nvim-nio", version = vim.version.range("*") },
  "https://github.com/theHamsta/nvim-dap-virtual-text",
  "https://github.com/rcarriga/nvim-dap-ui", -- TODO: use a stable version once there's a new release
  "https://github.com/Weissle/persistent-breakpoints.nvim",

  "https://github.com/Joakker/lua-json5",
}, { load = false })

-- the whole debug stack is only loaded on the first debug keypress
local load = util.lazy("LazyDap", function()
  vim.cmd.packadd("nvim-dap-go")
  vim.cmd.packadd("nvim-dap")
  vim.cmd.packadd("mason-nvim-dap.nvim")
  vim.cmd.packadd("nvim-nio")
  vim.cmd.packadd("nvim-dap-virtual-text")
  vim.cmd.packadd("nvim-dap-ui")
  vim.cmd.packadd("persistent-breakpoints.nvim")
  vim.cmd.packadd("lua-json5")

  vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "red" })
  vim.api.nvim_set_hl(0, "DapBreakpointCondition", { fg = "yellow" })
  vim.api.nvim_set_hl(0, "DapLogPoint", { fg = "blue" })
  vim.api.nvim_set_hl(0, "DapStopped", { fg = "green" })
  vim.api.nvim_set_hl(0, "DapBreakpointRejected", { fg = "grey" })

  vim.fn.sign_define("DapBreakpoint", { text = "", texthl = "DapBreakpoint" })
  vim.fn.sign_define("DapBreakpointCondition", { text = "", texthl = "DapBreakpointCondition" })
  vim.fn.sign_define("DapLogPoint", { text = "", texthl = "DapLogPoint" })
  vim.fn.sign_define("DapStopped", { text = "󰁕", texthl = "DapStopped" })
  vim.fn.sign_define("DapBreakpointRejected", { text = "", texthl = "DapBreakpointRejected" })

  require("mason-nvim-dap").setup({
    automatic_installation = true,
    automatic_setup = true,
    ensure_installed = {
      "delve",
      "js",
    },
    handlers = {
      function(config)
        require("mason-nvim-dap").default_setup(config)
      end,
    },
  })

  require("nvim-dap-virtual-text").setup({
    commented = true,
    only_first_definition = false,
    all_references = true,
    virt_text_pos = "eol",
  })

  -- NOTE: This line will result in a `module 'json5' not found` error on first
  -- install. This can be ignored as in the install script is run _after_ this
  -- line is called, and a restart resolves that error.
  require("dap.ext.vscode").json_decode = require("json5").parse

  local dap, dapui = require("dap"), require("dapui")
  dapui.setup({
    expand_lines = false,
  })
  dap.listeners.before.attach.dapui_config = function()
    dapui.open()
  end
  dap.listeners.before.launch.dapui_config = function()
    dapui.open()
  end
  dap.listeners.before.event_terminated.dapui_config = function()
    dapui.close()
  end
  dap.listeners.before.event_exited.dapui_config = function()
    dapui.close()
  end

  require("persistent-breakpoints").setup({
    load_breakpoints_event = { "BufReadPost" },
  })

  require("dap-go").setup({
    build_flags = "-tags=windows,linux,unittest,e2e",
  })
end)

vim.keymap.set({ "n" }, "<leader>dk", function()
  load()
  require("dapui").toggle()
end, { desc = "Toggle debug UI" })

vim.keymap.set({ "n" }, "<leader>dp", function()
  load()
  require("persistent-breakpoints.api").toggle_breakpoint()
end, { desc = "Toggle breakpoint" })
vim.keymap.set({ "n" }, "<leader>dP", function()
  load()
  require("persistent-breakpoints.api").clear_all_breakpoints()
end, { desc = "Clear breakpoint" })

vim.keymap.set({ "n" }, "<leader>du", function()
  load()
  require("dap").continue()
end, { desc = "Continue program" })
vim.keymap.set({ "n" }, "<leader>dU", function()
  load()
  require("dap").run_to_cursor()
end, { desc = "Run to cursor" })
vim.keymap.set({ "n" }, "<leader>di", function()
  load()
  require("dap").step_into()
end, { desc = "Step into" })
vim.keymap.set({ "n" }, "<leader>dI", function()
  load()
  require("dap").step_out()
end, { desc = "Step out" })
vim.keymap.set({ "n" }, "<leader>do", function()
  load()
  require("dap").step_over()
end, { desc = "Step over" })
vim.keymap.set({ "n" }, "<leader>dO", function()
  load()
  require("dap").step_back()
end, { desc = "Step back" })
vim.keymap.set({ "n" }, "<leader>dy", function()
  load()
  require("dap").restart()
end, { desc = "Restart program" })
vim.keymap.set({ "n" }, "<leader>dY", function()
  load()
  require("dap").terminate()
end, { desc = "Terminate program" })
