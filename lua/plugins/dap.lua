-- ~/.config/nvim/lua/plugins/dap.lua
-- Debugger. codelldb debugs C, C++ and Rust (Rust launches via <leader>ld, set up by rustaceanvim);
-- debugpy debugs Python. Both are installed by Mason. <leader>d = Debug.

return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      { "theHamsta/nvim-dap-virtual-text", opts = { virt_text_pos = "eol" } },
      "mfussenegger/nvim-dap-python",
    },
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: Start / continue" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: Step over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: Step into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: Step out" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Start / continue" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Conditional breakpoint" },
      { "<leader>dl", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log message: ")) end, desc = "Logpoint" },
      { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Step over" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step into" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Step out" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
      { "<leader>dR", function() require("dap").run_last() end, desc = "Run last" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle debugger UI" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "x" }, desc = "Evaluate expression" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")

      -- Gutter icons
      local signs = {
        DapBreakpoint = { " ", "DiagnosticError" },
        DapBreakpointCondition = { " ", "DiagnosticWarn" },
        DapLogPoint = { " ", "DiagnosticInfo" },
        DapStopped = { "󰁕 ", "DiagnosticOk", "Visual" },
        DapBreakpointRejected = { " ", "DiagnosticError" },
      }
      for name, s in pairs(signs) do
        vim.fn.sign_define(name, { text = s[1], texthl = s[2], linehl = s[3], numhl = s[3] })
      end

      dapui.setup({
        layouts = {
          {
            elements = {
              { id = "scopes", size = 0.4 },
              { id = "breakpoints", size = 0.2 },
              { id = "stacks", size = 0.2 },
              { id = "watches", size = 0.2 },
            },
            size = 40,
            position = "left",
          },
          { elements = { { id = "repl", size = 0.5 }, { id = "console", size = 0.5 } }, size = 0.25, position = "bottom" },
        },
      })
      dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui"] = function() dapui.close() end

      -- C / C++ via codelldb (build with -g first, e.g. g++ -g main.cpp -o main)
      dap.adapters.codelldb = { type = "executable", command = "codelldb" }
      dap.configurations.cpp = {
        {
          name = "Launch executable",
          type = "codelldb",
          request = "launch",
          program = function() return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file") end,
          args = function() return vim.split(vim.fn.input("Args: "), " ", { trimempty = true }) end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
      }
      dap.configurations.c = dap.configurations.cpp

      -- Python via Mason's debugpy (uses the project's venv python for the program itself)
      local debugpy = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
      if vim.uv.fs_stat(debugpy) then require("dap-python").setup(debugpy) end
    end,
  },
}
