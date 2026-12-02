return {
    {
        "mfussenegger/nvim-lint",
        optional = true,
        opts = function(_, opts)
            -- nvim-lint pipes markdown through markdownlint-cli2's stdin, so the
            -- tool never sees a filename and looks for .markdownlint-cli2.yaml in
            -- the process cwd instead of next to the file. Re-register the linter
            -- as a function -- nvim-lint calls it per run -- so cwd follows the
            -- buffer. That restores per-directory config, which is how ~/devlog
            -- relaxes the prose rules without loosening them for repo docs.
            local ok, base = pcall(require, "lint.linters.markdownlint-cli2")
            if ok then
                require("lint").linters["markdownlint-cli2"] = function()
                    local dir = vim.fn.expand("%:p:h")
                    return vim.tbl_extend("force", base, {
                        cwd = vim.fn.isdirectory(dir) == 1 and dir or nil,
                    })
                end
            end
            return opts
        end,
    },
}
