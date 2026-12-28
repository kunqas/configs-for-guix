local ok_ll, ll = pcall(require, 'lualine')
if not ok_ll then return end

local c = require('palette')

local theme = {
  normal = {
    a = { fg = c.bg, bg = c.bright_white, gui = 'bold' },
    b = { fg = c.fg, bg = c.surface0 },
    c = { fg = c.overlay1, bg = 'NONE' },
  },
  insert = { a = { fg = c.bg, bg = c.green, gui = 'bold' } },
  visual = { a = { fg = c.bg, bg = c.magenta, gui = 'bold' } },
  replace = { a = { fg = c.bg, bg = c.red, gui = 'bold' } },
  command = { a = { fg = c.bg, bg = c.yellow, gui = 'bold' } },
  inactive = {
    a = { fg = c.overlay1, bg = 'NONE' },
    b = { fg = c.overlay1, bg = 'NONE' },
    c = { fg = c.overlay1, bg = 'NONE' },
  },
}

local function filename_icon()
  local name = vim.fn.expand('%:.')
  if name == '' then return '[No Name]' end
  local ft = vim.bo.filetype
  local icon = nil
  if ft == 'scheme' then
    icon = 'λ'
  else
    local ok, di = pcall(require, 'nvim-web-devicons')
    if ok then icon = di.get_icon_by_filetype(ft) end
  end
  local mod = vim.bo.modified and ' ●' or ''
  if icon and icon ~= '' then
    return name .. ' ' .. icon .. mod
  end
  return name .. mod
end

ll.setup({
  options = {
    theme = theme,
    icons_enabled = true,
    component_separators = '│',
    section_separators = '',
    globalstatus = true,
  },
  sections = {
    lualine_a = { { 'mode', icon = '' } },
    lualine_b = {
      { 'branch', icon = '' },
      { 'diff', symbols = { added = ' ', modified = ' ', removed = ' ' } },
      filename_icon,
    },
    lualine_c = {
      { 'diagnostics', symbols = { error = ' ', warn = ' ', info = ' ', hint = '󰌵 ' } },
    },
    lualine_x = {},
    lualine_y = {
      { 'progress', icon = '󰉸' },
      { 'location', icon = '' },
    },
    lualine_z = {
      function() return ' ' .. os.date('%H:%M') end,
    },
  },
})
