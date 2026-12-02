-- Dev log: one markdown file per month, timestamped entries appended to it.
-- Keymaps live in config/keymaps.lua (<leader>jj / <leader>jn).

local M = {}

-- Change this if the log should live somewhere else.
M.dir = vim.fn.expand("~/devlog")

local function path()
    return M.dir .. "/" .. os.date("%Y-%m") .. ".md"
end

--- True when `buf` is a file inside the log directory.
function M.is_log(buf)
    local name = vim.fn.resolve(vim.api.nvim_buf_get_name(buf or 0))
    return name ~= "" and vim.startswith(name, vim.fn.resolve(M.dir) .. "/")
end

--- Journal-only overrides. Rough notes, written one sentence per line, so no
--- spellcheck and no hard wrapping -- unlike markdown generally, which
--- config/options.lua wraps at 80.
function M.apply_local_opts()
    vim.opt_local.spell = false
    vim.opt_local.textwidth = 0
end

--- Open this month's log file, creating the directory on first use.
function M.open()
    vim.fn.mkdir(M.dir, "p")
    vim.cmd.edit(vim.fn.fnameescape(path()))
    M.apply_local_opts() -- in case the FileType autocmd already ran
end

--- Append a timestamped entry under today's date header, then start insert.
--- Adds the date header only if today's isn't already in the file.
function M.new_entry()
    if vim.fn.resolve(vim.fn.expand("%:p")) ~= vim.fn.resolve(path()) then
        M.open()
    end

    local day = os.date("## %Y-%m-%d (%a)")
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local fresh = #lines == 1 and lines[1] == ""

    local has_day = false
    for _, line in ipairs(lines) do
        if line == day then
            has_day = true
            break
        end
    end

    local add = {}
    if fresh then
        -- H1 title keeps markdownlint's MD041 happy from the first entry on
        vim.list_extend(add, { os.date("# Dev log -- %Y-%m"), "" })
    end
    if not has_day then
        if not fresh then
            table.insert(add, "")
        end
        table.insert(add, day)
        table.insert(add, "")
    elseif not fresh and lines[#lines] ~= "" then
        table.insert(add, "")
    end
    table.insert(add, os.date("### %H:%M") .. " -- ")

    -- (0, -1) replaces the lone blank line of a new file; (-1, -1) appends.
    vim.api.nvim_buf_set_lines(0, fresh and 0 or -1, -1, false, add)
    vim.api.nvim_win_set_cursor(0, { vim.api.nvim_buf_line_count(0), 0 })
    vim.cmd.startinsert({ bang = true }) -- bang = append at end of line
end

return M
