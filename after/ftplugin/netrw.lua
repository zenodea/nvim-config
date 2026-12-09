vim.opt_local.winbar = '  Files'
vim.opt_local.winhighlight:append { WinBar = 'Directory', WinBarNC = 'Directory' }
vim.opt_local.signcolumn = 'no'
vim.keymap.set('n', 'H', 'gh', { buffer = true, remap = true, desc = 'Toggle dotfiles' })

-- Run netrw's own Enter action without sending the cursor through the ':' prompt.
local plug = '<Plug>NetrwLocalBrowseCheck'
if vim.fn.maparg('<CR>', 'n') == plug then
  local action = vim.fn.maparg(plug, 'n', false, true)
  if action.rhs and vim.startswith(action.rhs, ':<c-u>') then
    local rhs = action.rhs:gsub('^:<c%-u>', '<Cmd>'):gsub('<SID>', '<SNR>' .. action.sid .. '_')
    vim.keymap.set('n', '<CR>', rhs, { buffer = true, silent = true, nowait = true })
  end
end
