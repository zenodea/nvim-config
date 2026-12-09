-- The nested multiplexer owns navigation before the outer Rex/herdr pane.
vim.g.tmux_navigator_no_mappings = 1
for key, dir in pairs { h = 'Left', j = 'Down', k = 'Up', l = 'Right' } do
  vim.keymap.set('n', '<C-' .. key .. '>', function()
    if not vim.env.TMUX and vim.env.REX_SESSION and vim.env.REX_BLOCK then
      require('config.rex').navigate(key)
    elseif vim.env.TMUX or not vim.env.HERDR_PANE_ID then
      vim.cmd('TmuxNavigate' .. dir)
    else
      local win = vim.api.nvim_get_current_win()
      vim.cmd('wincmd ' .. key)
      if vim.api.nvim_get_current_win() == win then
        vim.system { vim.env.HERDR_BIN_PATH or 'herdr', 'pane', 'focus', '--direction', dir:lower(), '--pane', vim.env.HERDR_PANE_ID }
      end
    end
  end)
end
vim.keymap.set('n', '<C-\\>', '<cmd>TmuxNavigatePrevious<cr>')
