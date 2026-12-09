-- Tmux navigator
require 'config.pane_keys'

require('flash').setup {
  modes = {
    char = {
      enabled = true,
      -- This replaces f/F/t/T
      jump_labels = true,
    },
  },
}
-- Normal Flash jump
vim.keymap.set({ 'n', 'x', 'o' }, 's', function()
  require('flash').jump()
end, { desc = 'Flash' })
-- Replace f / F / t / T
vim.keymap.set({ 'n', 'x', 'o' }, 'f', function()
  require('flash').jump { mode = 'char' }
end, { desc = 'Flash f' })
vim.keymap.set({ 'n', 'x', 'o' }, 'F', function()
  require('flash').jump { mode = 'char', backwards = true }
end, { desc = 'Flash F' })
vim.keymap.set({ 'n', 'x', 'o' }, 't', function()
  require('flash').jump { mode = 'char', jump = { inclusive = false } }
end, { desc = 'Flash t' })
vim.keymap.set({ 'n', 'x', 'o' }, 'T', function()
  require('flash').jump { mode = 'char', backwards = true, jump = { inclusive = false } }
end, { desc = 'Flash T' })
