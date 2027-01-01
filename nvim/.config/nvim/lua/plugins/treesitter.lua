return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        require("nvim-treesitter").install { "c", "cpp" } -- no-op if already installed

        vim.api.nvim_create_autocmd("FileType", {
            pattern = { "c", "cpp" },
            -- pcall: the parser may still be installing on first launch
            callback = function() pcall(vim.treesitter.start) end,
        })
    end,
}
