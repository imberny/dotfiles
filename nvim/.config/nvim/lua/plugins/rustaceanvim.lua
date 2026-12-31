return {
    "mrcjkb/rustaceanvim",
    -- To avoid being surprised by breaking changes,
    -- I recommend you set a version range
    version = "^9",
    -- This plugin implements proper lazy-loading (see :h lua-plugin-lazy).
    -- No need for lazy.nvim to lazy-load it.
    lazy = false,
    init = function()
        vim.g.rustaceanvim = {
            server = {
                default_settings = {
                    ["rust-analyzer"] = {
                        -- Remove for crates with mutually exclusive features
                        cargo = { features = "all" },
                        check = {
                            command = "clippy",
                            allTargets = true, -- also lint tests, examples and benches
                            -- Everything after "--" is passed to clippy itself
                            extraArgs = {
                                "--no-deps",
                                "--",
                                "-W",
                                "clippy::pedantic",
                                "-W",
                                "clippy::unwrap_used",
                            },
                        },
                    },
                },
            },
        }
    end,
}
