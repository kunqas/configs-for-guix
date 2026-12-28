local function open_dashboard()
  if vim.fn.argc() > 0 or vim.api.nvim_buf_get_name(0) ~= '' then
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  local v = vim.version()
  local w = vim.o.columns
  local h = vim.o.lines
  local elapsed = (vim.uv.hrtime() - _G._start_ns) / 1e9

  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = 'dashboard'

  vim.wo.number = false
  vim.wo.relativenumber = false
  vim.wo.signcolumn = 'no'
  vim.wo.cursorline = false
  vim.wo.list = false

  local function center(str)
    local pad = math.max(0, math.floor((w - vim.fn.strdisplaywidth(str)) / 2))
    return string.rep(' ', pad) .. str
  end

  local function open_file(path)
    pcall(vim.cmd, 'edit ' .. vim.fn.fnameescape(path))
  end

  local logo = {
    '⢸⣿⣿⣷⣄⠀⠀⢸⣿⣿⣿⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⠀⢀⣤⣶⣾⣿⣿⣿⣷⣶⣤⡀⠘⣿⣿⣿⣧⠀⠀⠀⠀⢀⣿⣿⣿⣿⣿⣿⣿⣿⢸⣿⣿⣿⣧⠀⠀⠀⠀⣼⣿⣿⣿⡆',
    '⢸⣿⣿⣿⣿⣷⣄⢸⣿⣿⣿⢸⣿⣿⣿⠿⠿⠿⠿⠿⠿⠀⣰⣿⣿⣿⣿⠿⠿⢿⣿⣿⣿⣿⡄⢹⣿⣿⣿⣇⠀⠀⠀⣾⣿⣿⣿⡇⢸⣿⣿⣿⢸⣿⣿⣿⣿⣧⡀⢀⣾⣿⣿⣿⣿⡇',
    '⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⢸⣿⣿⣿⣤⣤⣤⣤⠀⠀⠀⣿⣿⣿⣿⠁⠀⠀⠀⠘⣿⣿⣿⣷⠈⢿⣿⣿⣿⡀⠀⢰⣿⣿⣿⡟⠀⢸⣿⣿⣿⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇',
    '⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⢸⣿⣿⣿⠛⠛⠛⠛⠀⠀⠀⣿⣿⣿⣿⠀⠀⠀⠀⠀⣿⣿⣿⣿⠀⠘⣿⣿⣿⡇⠀⣿⣿⣿⡿⠁⠀⢸⣿⣿⣿⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇',
    '⢸⣿⣿⣿⠙⢿⣿⣿⣿⣿⣿⢸⣿⣿⣿⣶⣶⣶⣶⣶⣶⣤⢻⣿⣿⣿⣧⣤⣤⣤⣾⣿⣿⣿⠇⠀⠀⢻⣿⣿⣯⣴⣿⣿⣿⠁⠀⠀⢸⣿⣿⣿⢸⣿⣿⣿⠈⠹⣿⣿⡟⠉⣿⣿⣿⡇',
    '⢸⣿⣿⣿⠀⠀⠙⢿⣿⣿⣿⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⠙⠻⢿⣿⣿⣿⣿⣿⠿⠟⠋⠀⠀⠀⠀⠹⣿⣿⣿⣿⡿⠏⠀⠀⠀⢸⣿⣿⣿⢸⣿⣿⣿⠀⠀⠹⠏⠀⠀⣿⣿⣿⡇',
  }

  local recent = {}
  local maxw = 13
  for _, f in ipairs(vim.v.oldfiles or {}) do
    if vim.fn.filereadable(f) == 1 and not f:match('^/gnu/store/') then
      local short = vim.fn.fnamemodify(f, ':~')
      local label = string.format('[%d] %s', #recent + 1, short)
      maxw = math.max(maxw, vim.fn.strdisplaywidth(label))
      table.insert(recent, { path = f, label = label })
      if #recent >= 8 then break end
    end
  end

  local rpad = string.rep(' ', math.max(0, math.floor((w - maxw) / 2)))
  local total_h = #logo + 5 + math.max(1, #recent)
  local top_pad = math.max(0, math.floor((h - total_h) / 2))
  local out = {}
  local hls = {}
  local fmap = {}

  for _ = 1, top_pad do
    table.insert(out, '')
  end

  for _, line in ipairs(logo) do
    table.insert(out, center(line))
    table.insert(hls, { #out - 1, 'DashLogo', 0, -1 })
  end

  table.insert(out, '')
  table.insert(out, center(string.format('Neovim v%d.%d.%d', v.major, v.minor, v.patch)))
  table.insert(hls, { #out - 1, 'DashVersion', 0, -1 })
  table.insert(out, center(string.format('Started in %.4f seconds', elapsed)))
  table.insert(hls, { #out - 1, 'DashTime', 0, -1 })
  table.insert(out, '')
  table.insert(out, rpad .. 'Recent Files:')
  table.insert(hls, { #out - 1, 'DashHeader', 0, -1 })

  for i, entry in ipairs(recent) do
    local klen = #string.format('[%d]', i)
    table.insert(out, rpad .. entry.label)
    table.insert(hls, { #out - 1, 'DashKey', #rpad, #rpad + klen })
    table.insert(hls, { #out - 1, 'DashFile', #rpad + klen, -1 })
    fmap[#out] = entry.path
    vim.keymap.set('n', tostring(i), function()
      open_file(entry.path)
    end, { buffer = buf, nowait = true })
  end

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, out)
  local ns = vim.api.nvim_create_namespace('dashboard')
  for _, item in ipairs(hls) do
    vim.api.nvim_buf_add_highlight(buf, ns, item[2], item[1], item[3], item[4])
  end
  vim.bo[buf].modifiable = false

  vim.keymap.set('n', '<CR>', function()
    local target = fmap[vim.api.nvim_win_get_cursor(0)[1]]
    if target then open_file(target) end
  end, { buffer = buf })
  vim.keymap.set('n', 'q', '<cmd>qa<CR>', { buffer = buf })
end

vim.api.nvim_create_autocmd('VimEnter', { callback = open_dashboard })

vim.api.nvim_create_autocmd('BufWinEnter', {
  callback = function()
    if vim.bo.filetype ~= 'dashboard' and vim.bo.buftype == '' then
      vim.wo.number = true
      vim.wo.relativenumber = true
      vim.wo.signcolumn = 'yes'
      vim.wo.cursorline = true
      vim.wo.list = true
    end
  end,
})
