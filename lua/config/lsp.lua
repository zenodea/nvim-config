-- One primary server per filetype. Reuse installed tools; never install on startup.
local servers = {
  lua_ls = { cmd = { 'lua-language-server' }, filetypes = { 'lua' }, root_markers = { { '.luarc.json', '.luarc.jsonc', '.stylua.toml', '.git' } } },
  pyright = { cmd = { 'pyright-langserver', '--stdio' }, filetypes = { 'python' }, root_markers = { { 'pyrightconfig.json', 'pyproject.toml', 'setup.py' }, '.git' } },
  ts_ls = { cmd = { 'typescript-language-server', '--stdio' }, filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }, root_markers = { { 'tsconfig.json', 'jsconfig.json', 'package.json' }, '.git' } },
  gopls = { cmd = { 'gopls' }, filetypes = { 'go', 'gomod', 'gowork' }, root_markers = { 'go.work', 'go.mod', '.git' } },
  rust_analyzer = { cmd = { 'rust-analyzer' }, filetypes = { 'rust' }, root_markers = { 'Cargo.toml' }, workspace_required = true },
  clangd = { cmd = { 'clangd' }, filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' }, root_markers = { { '.clangd', 'compile_commands.json', 'compile_flags.txt' }, '.git' } },
  bashls = { cmd = { 'bash-language-server', 'start' }, filetypes = { 'bash', 'sh' } },
  nushell = { cmd = { 'nu', '--lsp' }, filetypes = { 'nu' } },
  jsonls = { cmd = { 'vscode-json-language-server', '--stdio' }, filetypes = { 'json', 'jsonc' } },
  yamlls = { cmd = { 'yaml-language-server', '--stdio' }, filetypes = { 'yaml' } },
  html = { cmd = { 'vscode-html-language-server', '--stdio' }, filetypes = { 'html' } },
  cssls = { cmd = { 'vscode-css-language-server', '--stdio' }, filetypes = { 'css', 'scss', 'less' } },
  taplo = { cmd = { 'taplo', 'lsp', 'stdio' }, filetypes = { 'toml' } },
  zls = { cmd = { 'zls' }, filetypes = { 'zig', 'zir' }, root_markers = { 'build.zig', '.git' } },
  terraformls = { cmd = { 'terraform-ls', 'serve' }, filetypes = { 'terraform', 'terraform-vars' } },
  prismals = { cmd = { 'prisma-language-server', '--stdio' }, filetypes = { 'prisma' } },
  dockerls = { cmd = { 'docker-langserver', '--stdio' }, filetypes = { 'dockerfile' } },
  docker_compose = { cmd = { 'docker-compose-langserver', '--stdio' }, filetypes = { 'yaml.docker-compose' } },
}

-- Make vim.api discoverable in these dotfiles, without treating other Lua projects as Neovim plugins.
servers.lua_ls.before_init = function(_, config)
  if config.root_dir and vim.uv.fs_realpath(config.root_dir) == vim.uv.fs_realpath(vim.fn.stdpath('config')) then
    config.settings = { Lua = { runtime = { version = 'LuaJIT' }, workspace = { library = { vim.env.VIMRUNTIME .. '/lua' }, checkThirdParty = false } } }
  end
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('dotfiles-lsp-completion', { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client or not client:supports_method('textDocument/completion', ev.buf) then return end
    vim.lsp.completion.enable(true, client.id, ev.buf, {
      autotrigger = true,
      commit_characters = false,
      convert = function(item)
        local label = vim.lsp.protocol.CompletionItemKind[item.kind] or 'Text'
        local icon, hl = MiniIcons.get('lsp', label:lower())
        return { kind = icon, kind_hlgroup = hl, menu = label }
      end,
    })
  end,
})

local mason_bin = vim.fn.stdpath('data') .. '/mason/bin/'
for name, config in pairs(servers) do
  local exe = config.cmd[1]
  local path = vim.fn.executable(mason_bin .. exe) == 1 and mason_bin .. exe or vim.fn.exepath(exe)
  if path ~= '' then
    config.cmd[1] = path
    config.root_markers = config.root_markers or { '.git' }
    vim.lsp.config(name, config)
    vim.lsp.enable(name)
  end
end
