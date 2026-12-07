-- compile.lua — ,r saves, compiles and runs the current file in a right split.
local M = {}

local q = vim.fn.shellescape

-- Each entry gets the bare file name and returns a shell command; it runs in the
-- file's own directory (so "./out" works however the file was opened, and a
-- -DLOCAL freopen("input.txt") finds the file next to the source).
local commands = {
    cpp = function(f)
        local out = f:gsub("%.%w+$", "")
        return ("g++ %s -DLOCAL -o %s && %s"):format(q(f), q(out), q("./" .. out))
    end,
    c = function(f)
        local out = f:gsub("%.%w+$", "")
        return ("gcc %s -DLOCAL -o %s && %s"):format(q(f), q(out), q("./" .. out))
    end,
    python = function(f) return "python3 " .. q(f) end,
    javascript = function(f) return "node " .. q(f) end,
    sh = function(f) return "bash " .. q(f) end,
    typst = function(f) return "typst compile " .. q(f) end,
}

function M.compile_and_run()
    local cmd = commands[vim.bo.filetype]
    if not cmd then
        vim.notify("No run command for filetype '" .. vim.bo.filetype .. "'", vim.log.levels.WARN)
        return
    end
    vim.cmd("write")
    -- Not expand("%"): that is absolute when the file was opened by a full path
    -- or lies outside the working directory, and "./" .. "/home/..." broke.
    local dir, name = vim.fn.expand("%:p:h"), vim.fn.expand("%:t")
    vim.cmd("rightbelow vsplit")
    vim.cmd("enew")
    vim.fn.jobstart(cmd(name), { term = true, cwd = dir })
    vim.cmd("startinsert")
end

function M.setup()
    vim.api.nvim_create_user_command("CompileAndRun", M.compile_and_run, {})
    vim.keymap.set("n", "<leader>r", M.compile_and_run, { desc = "Compile & run file" })
end

return M
