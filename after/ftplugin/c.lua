vim.bo.tabstop = 4
vim.bo.shiftwidth = 4
vim.bo.softtabstop = 4
vim.bo.expandtab = true
vim.bo.cindent = true
vim.bo.commentstring = "// %s"

local CFLAGS = "-std=c11 -Wall -Wextra -Wpedantic -g"
local SAN = "-fsanitize=address,undefined -fno-omit-frame-pointer"

local function makefile_dir()
    local found = vim.fs.find({ 'Makefile', 'makefile' }, {
        upward = true,
        path = vim.fn.expand('%:p:h'),
    })[1]
    return found and vim.fs.dirname(found) or nil
end

local function outdir()
    local d = vim.fn.stdpath('cache') .. '/cbuild'
    vim.fn.mkdir(d, 'p')
    return d
end

local function compile_cmd(sanitize)
    local src = vim.fn.expand('%:p')
    local bin = outdir() .. '/' .. vim.fn.expand('%:t:r')
    local flags = CFLAGS .. (sanitize and (' ' .. SAN) or '')
    return string.format('gcc %s %s -o %s -lm', flags, vim.fn.shellescape(src), vim.fn.shellescape(bin)), bin
end

local function term(cmd)
    vim.cmd('botright 15split')
    vim.cmd('terminal ' .. cmd)
    vim.cmd('startinsert')
end

local function build()
    vim.cmd('update')
    local dir = makefile_dir()
    if dir then
        local saved = vim.o.makeprg
        vim.o.makeprg = 'make -C ' .. vim.fn.fnameescape(dir)
        vim.cmd('make')
        vim.o.makeprg = saved
        vim.cmd('cwindow')
        return
    end
    local cmd = compile_cmd(true)
    vim.cmd('cexpr system(' .. vim.fn.string(cmd) .. ')')
    vim.cmd('cwindow')
end

local function run()
    vim.cmd('update')
    local cmd, bin = compile_cmd(true)
    term(cmd .. ' && ' .. vim.fn.shellescape(bin))
end

local function memcheck()
    vim.cmd('update')
    local cmd, bin = compile_cmd(false)
    if vim.fn.executable('valgrind') == 1 then
        term(cmd .. ' && valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes ' .. vim.fn.shellescape(bin))
    else
        -- macOS su Apple Silicon: niente valgrind, c'è leaks
        term(cmd .. ' && MallocStackLogging=1 leaks --atExit -- ' .. vim.fn.shellescape(bin))
    end
end

local function debugger()
    vim.cmd('update')
    local cmd, bin = compile_cmd(false)
    local dbg = vim.fn.executable('gdb') == 1 and 'gdb -q ' or 'lldb ' -- macOS: niente gdb
    term(cmd .. ' && ' .. dbg .. vim.fn.shellescape(bin))
end

local opts = { buffer = true }
vim.keymap.set('n', '<leader>cb', build, vim.tbl_extend('force', opts, { desc = 'C: compila' }))
vim.keymap.set('n', '<leader>cr', run, vim.tbl_extend('force', opts, { desc = 'C: compila e esegui' }))
vim.keymap.set('n', '<leader>cm', memcheck, vim.tbl_extend('force', opts, { desc = 'C: memoria (valgrind o leaks)' }))
vim.keymap.set('n', '<leader>cd', debugger, vim.tbl_extend('force', opts, { desc = 'C: debugger (gdb o lldb)' }))
