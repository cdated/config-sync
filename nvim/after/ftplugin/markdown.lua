-- Readable soft-wrapping for markdown. `wrap`, `linebreak` and `textwidth` are
-- set by config/options.lua (80 columns); this adds the parts it leaves out.
-- Journal files turn textwidth back off -- see config/devlog.lua.

vim.opt_local.breakindent = true -- wrapped lines keep the list indent
vim.opt_local.showbreak = "↳ "

-- Move by visual line so j/k follow what's on screen. A count still means
-- real lines, so 5j keeps working with relative/absolute numbers.
local function visual_line(key)
    return function()
        return vim.v.count == 0 and ("g" .. key) or key
    end
end

for _, key in ipairs({ "j", "k" }) do
    vim.keymap.set({ "n", "x" }, key, visual_line(key), { buffer = true, expr = true })
end
vim.keymap.set({ "n", "x" }, "0", "g0", { buffer = true })
vim.keymap.set({ "n", "x" }, "$", "g$", { buffer = true })
