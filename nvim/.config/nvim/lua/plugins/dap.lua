return {
    {
        "mfussenegger/nvim-dap",
        keys = {
            { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
            {
                "<leader>dB",
                function()
                    vim.ui.input({ prompt = "Condition: " }, function(cond)
                        if cond then require("dap").set_breakpoint(cond) end
                    end)
                end,
                desc = "Conditional breakpoint",
            },
            { "<leader>dr", function() vim.cmd.RustLsp "debuggables" end, desc = "Rust debuggables" },
            {
                "<leader>dl",
                function() vim.cmd.RustLsp { "debuggables", bang = true } end,
                desc = "Rerun last debuggable",
            },
            { "<leader>dq", function() require("dap").terminate() end, desc = "Terminate" },
            { "<F5>", function() require("dap").continue() end, desc = "Debug: continue" },
            { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
            { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
            { "<F12>", function() require("dap").step_out() end, desc = "Debug: step out" },
        },
    },
    {
        "rcarriga/nvim-dap-ui",
        dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
        keys = {
            { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle debug UI" },
            { "<leader>de", function() require("dapui").eval() end, mode = { "n", "v" }, desc = "Eval expression" },
        },
        opts = {},
    },
}
