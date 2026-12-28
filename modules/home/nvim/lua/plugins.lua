local ok_ts, ts = pcall(require, 'nvim-treesitter.configs')
if ok_ts then
  ts.setup({
    ensure_installed = { 'rust', 'zig', 'go', 'lua', 'python', 'nix', 'vim', 'vimdoc' },
    highlight = { enable = true, disable = { 'scheme' } },
    indent = { enable = true },
  })
end

local ok_rd, rd = pcall(require, 'rainbow-delimiters.setup')
if ok_rd then
  rd.setup({
    highlight = {
      'RainbowDelimiterRed',
      'RainbowDelimiterYellow',
      'RainbowDelimiterBlue',
      'RainbowDelimiterOrange',
      'RainbowDelimiterGreen',
      'RainbowDelimiterViolet',
      'RainbowDelimiterCyan',
    },
  })
end

local ok_gs, gs = pcall(require, 'gitsigns')
if ok_gs then gs.setup() end

local ok_tel, tel = pcall(require, 'telescope')
if ok_tel then
  tel.setup({
    defaults = {
      prompt_prefix = '  ',
      selection_caret = ' ❯ ',
      borderchars = { '─', '│', '─', '│', '┌', '┐', '┘', '└' },
      file_ignore_patterns = { '^%.git/', '/%.git/', '^target/', '^node_modules/', '^%.cache/', '^%.local/share/', '%.dtbo$', '%.o$', '%.so$' },
    },
  })
  pcall(tel.load_extension, 'fzf')
end

local ok_pal, pal = pcall(require, 'palette')
if ok_pal then
  vim.api.nvim_set_hl(0, 'CmpPmenu', { bg = pal.surface0, fg = pal.fg })
  vim.api.nvim_set_hl(0, 'CmpPmenuBorder', { bg = pal.surface0, fg = pal.surface2 })
  vim.api.nvim_set_hl(0, 'CmpPmenuSel', { bg = pal.surface2, fg = pal.bright_white, bold = true })
  vim.api.nvim_set_hl(0, 'CmpItemAbbr', { fg = pal.fg })
  vim.api.nvim_set_hl(0, 'CmpItemAbbrDeprecated', { fg = pal.overlay0, strikethrough = true })
end

local ok_cmp, cmp = pcall(require, 'cmp')
if ok_cmp then
  cmp.setup({
    experimental = { ghost_text = true },
    formatting = {
      fields = { 'abbr' },
    },
    window = {
      completion = cmp.config.window.bordered({
        border = 'single',
        scrollbar = false,
        winhighlight = 'Normal:CmpPmenu,FloatBorder:CmpPmenuBorder,CursorLine:CmpPmenuSel,Search:None',
      }),
      documentation = cmp.config.window.bordered({
        border = 'single',
        winhighlight = 'Normal:CmpPmenu,FloatBorder:CmpPmenuBorder,Search:None',
      }),
    },
    mapping = cmp.mapping.preset.insert({
      ['<C-Space>'] = cmp.mapping.complete(),
      ['<Tab>'] = cmp.mapping.confirm({ select = true }),
      ['<CR>'] = cmp.mapping.confirm({ select = true }),
      ['<C-n>'] = cmp.mapping.select_next_item(),
      ['<C-p>'] = cmp.mapping.select_prev_item(),
      ['<C-e>'] = cmp.mapping.abort(),
    }),
    sources = cmp.config.sources({
      { name = 'nvim_lsp' },
      { name = 'buffer' },
    }),
  })
end

vim.g.matchup_matchparen_offscreen = { method = 'popup' }
vim.g.matchup_surround_enabled = 1

local ok_ap, npairs = pcall(require, 'nvim-autopairs')
if ok_ap then
  npairs.setup({})
end
