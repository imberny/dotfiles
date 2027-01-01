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
            { "<leader>dt", function() vim.cmd.RustLsp "debug" end, desc = "Debug test at cursor" },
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
        config = function()
            local dap = require "dap"

            -- rustaceanvim only adds target/debug/deps, but Cargo puts libbevy_dylib.so in target/debug
            dap.listeners.on_config["cargo_dylibs"] = function(config)
                local path = type(config.env) == "table" and config.env.LD_LIBRARY_PATH
                if config.type ~= "codelldb" or not path then return config end
                config = vim.deepcopy(config)
                config.env.LD_LIBRARY_PATH = config.cwd .. "/target/debug:" .. path
                return config
            end

            -- Installed via mason (:MasonInstall codelldb). Also picked up by rustaceanvim.
            dap.adapters.codelldb = {
                type = "server",
                host = "127.0.0.1",
                port = "${port}",
                executable = { command = "codelldb", args = { "--port", "${port}" } },
            }

            dap.configurations.cpp = {
                {
                    name = "Launch executable",
                    type = "codelldb",
                    request = "launch",
                    program = function() return require("dap.utils").pick_file { executables = true } end,
                    cwd = "${workspaceFolder}",
                },
                {
                    name = "Attach to process",
                    type = "codelldb",
                    request = "attach",
                    pid = function() return require("dap.utils").pick_process() end,
                },
            }
            dap.configurations.c = dap.configurations.cpp

            -- Builds without freezing nvim, and returns the path of the executable
            local function cargo_build(args)
                return function()
                    local co = coroutine.running()
                    local cmd = vim.list_extend({ "cargo", "build", "--message-format=json-render-diagnostics" }, args)
                    vim.notify("Running cargo build " .. table.concat(args, " "))
                    vim.system(cmd, { text = true }, vim.schedule_wrap(function(out) coroutine.resume(co, out) end))
                    local out = coroutine.yield()
                    if out.code ~= 0 then
                        vim.notify(out.stderr, vim.log.levels.ERROR)
                        return dap.ABORT
                    end
                    for line in vim.gsplit(out.stdout, "\n", { trimempty = true }) do
                        local ok, msg = pcall(vim.json.decode, line)
                        if ok and msg.reason == "compiler-artifact" and type(msg.executable) == "string" then
                            return msg.executable
                        end
                    end
                    vim.notify("cargo built no executable", vim.log.levels.ERROR)
                    return dap.ABORT
                end
            end

            dap.configurations.rust = {
                {
                    name = "Bevy: debug (dev)",
                    type = "codelldb", -- the key in dap.adapters
                    request = "launch",
                    program = cargo_build { "--bin", "bevy_game", "--features", "dev" },
                    cwd = "${workspaceFolder}",
                    sourceLanguages = { "rust" },
                    env = function()
                        local libdir = vim.trim(vim.fn.system { "rustc", "--print", "target-libdir" })
                        return {
                            BEVY_ASSET_ROOT = vim.fn.getcwd(), -- otherwise assets are looked up next to the executable
                            LD_LIBRARY_PATH = vim.fn.getcwd() .. "/target/debug:" .. libdir, -- for the `dev` feature
                        }
                    end,
                },
            }
        end,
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
