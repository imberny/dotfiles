return {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
        local autopairs = require "nvim-autopairs"
        autopairs.setup {
            map_cr = false, -- <Enter> is mapped in lspconfig.lua, which calls autopairs when the completion menu is closed
        }

        -- Don't pair ' in rust: it gets in the way of lifetimes (&'a str, T: 'static)
        for _, rule in ipairs(autopairs.get_rules "'") do
            rule:with_pair(function()
                if vim.bo.filetype == "rust" then return false end
            end, 1)
        end
    end,
}
