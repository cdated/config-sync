-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

-- Journal files opt out of spellcheck and of the 80-column markdown wrap. This
-- has to run late: both LazyVim's FileType handler (spell) and the one in
-- config/options.lua (textwidth) fire after ftplugins, so an ftplugin setting
-- would just be overwritten.
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("devlog_opts", { clear = true }),
    pattern = "markdown",
    callback = function(ev)
        local devlog = require("config.devlog")
        if devlog.is_log(ev.buf) then
            devlog.apply_local_opts()
        end
    end,
})
