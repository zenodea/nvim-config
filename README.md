# nvim-config

Neovim 0.12+ config for [zenodea/dotfiles](https://github.com/zenodea/dotfiles). Only `nvim-treesitter` is managed by `vim.pack`, pinned in `nvim-pack-lock.json`.

## Vendored plugins

Neovim loads these local packages directly from `pack/vendor/start/`:

| Plugin | Upstream revision |
|---|---|
| Flash | [`b6346946`](https://github.com/folke/flash.nvim/tree/b6346946d10d07998efee029fb0f7a593806d0cd) |
| Snacks (images) | [`882c996c`](https://github.com/folke/snacks.nvim/tree/882c996cf28183f4d63640de0b4c02ec886d01f2) |
| Gitsigns | [`31d6fb2d`](https://github.com/lewis6991/gitsigns.nvim/tree/31d6fb2d618bca1482b9f274751ead5f03461408) |

Each directory contains unmodified upstream `lua/`, `doc/`, `README.md`, `LICENSE`, and any `plugin/` and `queries/` directories. Snacks also includes `docs/examples/` for its config API. To update one plugin, replace these paths from a single upstream revision, regenerate its `doc/tags` with `:helptags`, and update this table. On an existing install, move retired plugin checkouts out of `stdpath('data')/site/pack/core/opt/` **before** starting Neovim or `vim.pack` will add them back to the lockfile.

## Mini modules

`lua/mini/` contains unmodified `ai`, `base16`, `clue`, `extra`, `icons`, `pick`, `statusline`, and `surround` modules from [mini.nvim at `629bf6792187e11b4829411c1648f86f28df3963`](https://github.com/nvim-mini/mini.nvim/tree/629bf6792187e11b4829411c1648f86f28df3963). The upstream [MIT license](lua/mini/LICENSE) applies to those files and their matching help in `doc/`. Configure them in `lua/plugins/mini.lua`, not in the upstream files.

To update, copy the same eight `lua/mini/*.lua` files and matching `doc/mini-*.txt` files from one upstream commit, refresh `lua/mini/LICENSE`, run `:helptags ~/.config/nvim/doc`, and update the revision above. Mini is not updated by `vim.pack`.

## Theme

The parent dotfiles repo links this checkout to `~/.config/nvim` and renders the selected palette into `lua/dotfiles/theme.lua`. The file is ignored here, so switching themes never changes the submodule pin. Running Neovim instances watch the generated file. Without a rendered palette, Neovim keeps its default colors.
