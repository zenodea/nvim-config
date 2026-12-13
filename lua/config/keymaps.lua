local keymap = vim.keymap.set

-- Clear highlights on search when pressing <Esc> in normal mode
keymap('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
keymap('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode
keymap('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

require 'config.pane_keys'

-- Move lines in visual mode
keymap('v', 'J', ":m '>+1<CR>gv=gv")
keymap('v', 'K', ":m '<-2<CR>gv=gv")

-- Join lines and center
keymap('n', 'J', 'mzJ`z')

-- Recenter after a half-page jump so Ghostty's cursor trail stays visible.
keymap('n', '<C-d>', '<C-d>zz')
keymap('n', '<C-u>', '<C-u>zz')

-- Auto-indent paragraph
keymap('n', '=ap', "ma=ap'a")

-- Paste without yanking in visual mode
keymap('x', '<leader>p', '"_dP')

-- System clipboard yank
keymap({ 'n', 'v' }, '<leader>y', '"+y')
keymap('n', '<leader>Y', '"+Y')

-- Delete without yanking
keymap({ 'n', 'v' }, '<leader>d', '"_d')

-- Ctrl+C as Escape
keymap('i', '<C-c>', '<Esc>')

-- Browse suggestions without changing the typed text until Tab accepts one.
for key, arrow in pairs { ['<C-j>'] = '<Down>', ['<C-k>'] = '<Up>' } do
  keymap('i', key, function() return vim.fn.pumvisible() == 1 and arrow or key end, { expr = true })
end
keymap('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then
    return vim.fn.complete_info({ 'selected' }).selected == -1 and '<Down><C-y>' or '<C-y>'
  end
  if vim.snippet.active({ direction = 1 }) then return '<Cmd>lua vim.snippet.jump(1)<CR>' end
  return '<Tab>'
end, { expr = true, silent = true })

-- Disable Q
keymap('n', 'Q', '<nop>')

-- Make file executable
keymap('n', '<leader>cx', '<cmd>!chmod +x %<CR>', { silent = true })

keymap('n', '<leader>e', '<cmd>Lexplore<cr>', { desc = 'Toggle file tree' })
keymap('n', '<leader>o', require('config.explorer').focus, { desc = 'Focus file tree' })
keymap('n', '<leader>E', require('config.explorer').reveal, { desc = 'Reveal current file' })

-- Location list and quickfix navigation
keymap('n', '<leader>k', '<cmd>lnext<CR>zz', { desc = 'Next location list item' })
keymap('n', '<leader>j', '<cmd>lprev<CR>zz', { desc = 'Previous location list item' })

-- Maximize the current window; press again to restore the split layout
local restore_layout = nil
keymap('n', '<C-w>m', function()
  if restore_layout then
    vim.cmd(restore_layout)
    restore_layout = nil
  elseif vim.fn.winnr '$' > 1 then
    restore_layout = vim.fn.winrestcmd()
    vim.cmd 'wincmd _ | wincmd |'
  end
end, { desc = '[M]aximize window (toggle)' })
