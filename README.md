# nvim-config

Neovim 0.12+ config for [zenodea/dotfiles](https://github.com/zenodea/dotfiles). `init.lua` activates five plugins using `vim.pack`; their revisions are in `nvim-pack-lock.json`.

## Mini modules

`lua/mini/` contains unmodified `ai`, `base16`, `clue`, `extra`, `icons`, `pick`, `statusline`, and `surround` modules from [mini.nvim at `629bf6792187e11b4829411c1648f86f28df3963`](https://github.com/nvim-mini/mini.nvim/tree/629bf6792187e11b4829411c1648f86f28df3963). The upstream [MIT license](lua/mini/LICENSE) applies to those files and their matching help in `doc/`. Configure them in `lua/plugins/mini.lua`, not in the upstream files.

To update, copy the same eight `lua/mini/*.lua` files and matching `doc/mini-*.txt` files from one upstream commit, refresh `lua/mini/LICENSE`, run `:helptags ~/.config/nvim/doc`, and update the revision above. Mini is not updated by `vim.pack`.

## Theme

The parent dotfiles repo links this checkout to `~/.config/nvim` and renders the selected palette into `lua/dotfiles/theme.lua`. The file is ignored here, so switching themes never changes the submodule pin. Running Neovim instances watch the generated file. Without a rendered palette, Neovim keeps its default colors.
