return {
    "mason-org/mason.nvim",
    opts = {
        ui = {
            icons = {
                package_installed = "✓",
                package_pending = "➜",
                package_uninstalled = "✗",
            },
        },
    },
    config = function(_, opts)
        require("mason").setup(opts)

        -- Installed on startup if missing. Other tools come from the system package manager.
        local ensure_installed = { "codelldb", "lua-language-server", "selene" }

        local registry = require "mason-registry"
        local missing = vim.tbl_filter(function(name) return not registry.is_installed(name) end, ensure_installed)
        if #missing == 0 then return end

        registry.refresh(function()
            for _, name in ipairs(missing) do
                registry.get_package(name):install()
            end
        end)
    end,
}
