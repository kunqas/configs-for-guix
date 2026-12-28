local function project_root()
  local name = vim.api.nvim_buf_get_name(0)
  local base = name ~= '' and name or vim.fn.getcwd()
  return vim.fs.root(base, { '.git', 'Cargo.toml', 'build.zig', 'guix.scm', 'go.mod' })
    or (name ~= '' and vim.fs.dirname(name) or vim.fn.getcwd())
end

local function find_file()
  local dir = vim.fn.expand('%:p:h')
  if dir == '' then dir = vim.fn.getcwd() end
  vim.api.nvim_feedkeys(':e ' .. dir .. '/', 'n', false)
  vim.schedule(function() vim.fn.wildtrigger() end)
end

vim.keymap.set('c', '<Down>', function()
  return vim.fn.pumvisible() == 1 and '<C-n>' or '<Down>'
end, { expr = true })

vim.keymap.set('c', '<Up>', function()
  return vim.fn.pumvisible() == 1 and '<C-p>' or '<Up>'
end, { expr = true })

vim.api.nvim_create_autocmd('CmdlineChanged', {
  pattern = ':',
  callback = function()
    if vim.fn.getcmdline():match('^e%s') then
      vim.fn.wildtrigger()
    end
  end,
})

local map = vim.keymap.set
map('n', '<Esc>', vim.cmd.nohlsearch)
map('v', ';', '<Esc>')
map('n', '<A-a>', 'ggVG')
map('x', '<A-a>', '<Esc>ggVG')
map('n', '<A-y>', 'ggVG"+y')
map('x', '<A-y>', '<Esc>ggVG"+y')
map('n', 'x', 'V')
map('v', 'x', 'j')
map('n', 'U', '<C-r>')
map({ 'n', 'v' }, 'gh', '0')
map({ 'n', 'v' }, 'gs', '^')
map({ 'n', 'v' }, 'gl', '$')
map({ 'n', 'v' }, 'ge', 'G')
map('n', 'gn', vim.cmd.bnext)
map('n', 'gp', vim.cmd.bprevious)
map('n', 'gd', vim.lsp.buf.definition)
map('n', 'gr', vim.lsp.buf.references)
map('n', '<leader>k', vim.lsp.buf.hover)
map('n', '<leader>a', vim.lsp.buf.code_action)
map('n', '<leader>r', vim.lsp.buf.rename)
map('n', '<leader>s', function() require('telescope.builtin').lsp_document_symbols() end)
map('n', '<leader>d', function() require('telescope.builtin').diagnostics() end)
map('n', '<leader>f', find_file)
map('n', '<leader>/', function() require('telescope.builtin').live_grep({ cwd = project_root() }) end)
map('n', '<leader>b', function() require('telescope.builtin').buffers() end)
map('n', '<leader>g', function() require('telescope.builtin').git_status({ cwd = project_root() }) end)
map('n', '<leader>w', '<cmd>silent write<CR>')
map('n', '<leader>q', function()
  if vim.bo.buftype == 'terminal' then
    vim.cmd('bdelete!')
  else
    vim.cmd('close')
  end
end)
map('n', '<leader>t', function()
  vim.cmd('vsplit')
  vim.cmd('terminal')
  vim.cmd('startinsert')
end)
map('n', '<leader>cf', function() vim.lsp.buf.format({ async = true }) end)
map('n', '<leader>1', vim.cmd.only)
map('n', '<leader>m', '<C-w>x')
map('n', '<A-Tab>', '<C-w>w')
map('t', '<A-Tab>', '<C-\\><C-n><C-w>w')
map({ 'n', 'v' }, 'd', '"_d')
map({ 'n', 'v' }, 'D', '"_D')
map({ 'n', 'v' }, 'c', '"_c')
map({ 'n', 'v' }, 'C', '"_C')
map('n', '<leader>y', '"+yy')
map('v', '<leader>y', '"+y')
map('x', 'p', '"_d"+p')
map('n', '[d', vim.diagnostic.goto_prev)
map('n', ']d', vim.diagnostic.goto_next)
map('n', '[c', function() require('gitsigns').prev_hunk() end)
map('n', ']c', function() require('gitsigns').next_hunk() end)
map('n', '<leader>hp', function() require('gitsigns').preview_hunk() end)
map('n', '<leader>hr', function() require('gitsigns').reset_hunk() end)
map('t', '<Esc>', '<C-\\><C-n>')
