for key, dir in pairs { h = 'left', j = 'down', k = 'up', l = 'right' } do
  vim.keymap.set('n', '<C-' .. key .. '>', function()
    if not vim.env.TMUX and vim.env.REX_SESSION and vim.env.REX_BLOCK then
      return require('config.rex').navigate(key)
    end
    local win = vim.api.nvim_get_current_win()
    vim.cmd('wincmd ' .. key)
    if not vim.env.TMUX and vim.env.HERDR_PANE_ID and vim.api.nvim_get_current_win() == win then
      vim.system { vim.env.HERDR_BIN_PATH or 'herdr', 'pane', 'focus', '--direction', dir, '--pane', vim.env.HERDR_PANE_ID }
    end
  end, { desc = 'Move focus ' .. dir })
end
