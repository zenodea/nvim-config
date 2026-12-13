vim.opt_local.winbar = '  Files'
vim.opt_local.winhighlight:append { WinBar = 'Directory', WinBarNC = 'Directory' }
vim.opt_local.signcolumn = 'no'
vim.keymap.set('n', '<BS>', require('config.explorer').up, { buffer = true, nowait = true, desc = 'Show parent, keep branch open' })
vim.keymap.set('n', 'H', 'gh', { buffer = true, remap = true, desc = 'Toggle dotfiles' })

-- Keep netrw's actions, but don't enter the ':' prompt to run them.
local function direct(key, plug)
  if vim.fn.maparg(key, 'n') ~= plug then return end
  local action = vim.fn.maparg(plug, 'n', false, true)
  if not action.rhs or not vim.startswith(action.rhs, ':') then return end
  local body = action.rhs:sub(2):gsub('^<c%-u>', ''):gsub('<SID>', '<SNR>' .. action.sid .. '_')
  vim.keymap.set('n', key, '<Cmd>' .. body, { buffer = true, silent = true, nowait = true })
end
direct('<CR>', '<Plug>NetrwLocalBrowseCheck')
direct('<LeftMouse>', '<Plug>NetrwLeftmouse')
direct('-', '<Plug>NetrwBrowseUpDir') -- netrw also maps double-click to -
