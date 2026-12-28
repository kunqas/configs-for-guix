vim.g.mapleader = ' '
vim.g.loaded_matchit = 1

local o = vim.opt
o.swapfile = false
o.number = true
o.relativenumber = true
o.cursorline = true
o.termguicolors = true
o.signcolumn = 'yes'
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true
o.wrap = false
o.clipboard = 'unnamedplus'
o.updatetime = 250
o.ignorecase = true
o.smartcase = true
o.guicursor = 'n-v-c-i:block'
o.list = true
o.listchars = { tab = '  ', leadmultispace = '▏   ' }
o.fillchars = { eob = ' ' }
o.showmode = false
o.showtabline = 0
o.laststatus = 3
o.cmdheight = 0
o.wildmenu = true
o.wildmode = 'noselect:lastused,full'
o.wildoptions = 'pum'
o.wildignorecase = true
o.pumheight = 12
o.completeopt = { 'menu', 'menuone', 'noselect' }
o.shortmess:append('FIW')
