assert(vim.fn.has 'nvim-0.12' == 1, 'This config requires Neovim 0.12+ (vim.pack)')
require 'config.options'
require 'config.keymaps'
require 'config.autocmds'
require('config.rex').setup()

vim.pack.add({
  'https://github.com/christoomey/vim-tmux-navigator.git',
  'https://github.com/folke/flash.nvim.git',
  'https://github.com/folke/snacks.nvim.git',
  'https://github.com/lewis6991/gitsigns.nvim.git',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter.git', version = 'main' },
}, { confirm = false })

require 'plugins.mini'
require 'plugins.image'
require 'plugins.treesitter'
require 'plugins.navigation'
require 'plugins.git'
require('vim._core.ui2').enable()
