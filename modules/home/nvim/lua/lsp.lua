local caps = require('cmp_nvim_lsp').default_capabilities()

vim.lsp.config('*', { capabilities = caps })
vim.lsp.config('rust_analyzer', { cmd = { 'rust-analyzer' }, filetypes = { 'rust' }, root_markers = { 'Cargo.toml', '.git' } })
vim.lsp.config('zls', { cmd = { 'zls' }, filetypes = { 'zig' }, root_markers = { 'build.zig', '.git' } })
vim.lsp.config('lua_ls', { cmd = { 'lua-language-server' }, filetypes = { 'lua' }, root_markers = { '.luarc.json', '.git' } })
vim.lsp.config('gopls', { cmd = { 'gopls' }, filetypes = { 'go', 'gomod' }, root_markers = { 'go.work', 'go.mod', '.git' } })
vim.lsp.enable({ 'rust_analyzer', 'zls', 'lua_ls', 'gopls' })

vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = { '*.rs', '*.zig', '*.lua', '*.go' },
  callback = function()
    if #vim.lsp.get_clients({ bufnr = 0 }) > 0 then
      vim.lsp.buf.format({ async = false })
    end
  end,
})
