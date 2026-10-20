vim.pack.add({ { src = 'https://github.com/ojroques/nvim-bufdel' } })

require('bufdel').setup({
  next = 'alternate', -- or 'alternate', 'previous', 'next'
  quit = true,        -- close the window when the last buffer is closed
})

local function smart_close()
  -- cmdline-window (q:) -> only :quit is allowed here
  if vim.fn.getcmdwintype() ~= '' then
    vim.cmd('quit')
    return
  end

  local win = vim.api.nvim_get_current_win()
  local info = vim.fn.getwininfo(win)[1]

  -- cursor is in a loclist / quickfix window -> close it
  if info.loclist == 1 then
    vim.cmd('lclose')
    return
  end
  if info.quickfix == 1 then
    vim.cmd('cclose')
    return
  end

  -- preview window -> close it, keep the buffer
  if vim.wo[win].previewwindow then
    vim.cmd('pclose')
    return
  end

  local buf = vim.api.nvim_get_current_buf()

  -- buffer is also visible in another window -> close only this split
  if #vim.fn.win_findbuf(buf) > 1 then
    vim.api.nvim_win_close(win, false)
    return
  end

  -- special windows (help, plugin panels, ...) -> close the window, not a buffer
  if not vim.bo[buf].buflisted then
    if #vim.api.nvim_tabpage_list_wins(0) > 1 then
      vim.cmd('close')
    else
      vim.cmd('quit')
    end
    return
  end

  -- normal buffer: force-delete it (terminals, unsaved changes included),
  -- keep the window layout (quits on last buffer)
  vim.cmd('BufDel!')
end

vim.keymap.set('n', '<c-q>', smart_close, { desc = 'Smart close/quit' })
vim.keymap.set('i', '<c-q>', smart_close, { desc = 'Smart close/quit' })
vim.keymap.set('v', '<c-q>', smart_close, { desc = 'Smart close/quit' })
