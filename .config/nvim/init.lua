require("config.lazy")

-- LSPs --
vim.lsp.enable('clangd')

-- Keybindings --
vim.g.mapleader = " "
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, 
    { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, 
    { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, 
    { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, 
    { desc = 'Telescope help tags' })
vim.keymap.set('n', '<leader>e', vim.cmd.Ex, 
    { desc = 'Open file explorer'})

vim.keymap.set("n", "gd", vim.lsp.buf.definition, {
    desc = "Go to Definition",
})

vim.keymap.set("n", "gD", vim.lsp.buf.declaration, {
    desc = "Go to Declaration",
})

vim.keymap.set("n", "gr", vim.lsp.buf.references, {
    desc = "Find References",
})

vim.keymap.set("n", "gi", vim.lsp.buf.implementation, {
    desc = "Go to Implementation",
})

-- Vim Options --
vim.opt.tabstop=4
vim.opt.softtabstop=4
vim.opt.shiftwidth=4
vim.opt.ttyfast=true
vim.opt.wildmode=longest,list
vim.opt.autoindent=true
vim.opt.number=true
vim.opt.expandtab=true
vim.opt.colorcolumn="80"
vim.opt.cursorline=true
