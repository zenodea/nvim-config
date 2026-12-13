-- The palette lives in lua/dotfiles/theme.lua, which switch-theme regenerates
-- on every switch. Watching that file is what lets a running nvim follow along:
-- nvim exposes no reload hook to poke from outside, and the alternative —
-- hunting each instance's socket under $TMPDIR and --remote-send'ing into it —
-- is platform-specific and only reaches instances running at the time.

local MODULE = 'dotfiles.theme'

local function apply()
  package.loaded[MODULE] = nil
  local ok, theme = pcall(require, MODULE)
  if not ok then
    return
  end

  require('mini.base16').setup { palette = theme.palette, use_cterm = true }
  vim.cmd 'hi Normal guibg=NONE | hi NormalNC guibg=NONE | hi SignColumn guibg=NONE ctermbg=NONE | hi EndOfBuffer guibg=NONE'
  local p = theme.palette
  for group, spec in pairs {
    MiniStatuslineModeNormal = { fg = p.base0D, bold = true },
    MiniStatuslineModeInsert = { fg = p.base0B, bold = true },
    MiniStatuslineModeVisual = { fg = p.base0E, bold = true },
    MiniStatuslineModeReplace = { fg = p.base08, bold = true },
    MiniStatuslineModeCommand = { fg = p.base0A, bold = true },
    MiniStatuslineModeOther = { fg = p.base0D, bold = true },
    MiniStatuslineDevinfo = { fg = p.base05 },
    MiniStatuslineFilename = { fg = p.base03 },
    MiniStatuslineFileinfo = { fg = p.base03 },
    MiniStatuslineInactive = { fg = p.base03 },
    Pmenu = { fg = p.base05 },
    PmenuBorder = { fg = p.base03 },
    PmenuExtra = { fg = p.base03 },
    PmenuSel = { fg = p.base05, bg = p.base02 },
    PmenuMatch = { fg = p.base0E, bold = true },
    PmenuMatchSel = { fg = p.base0E, bg = p.base02, bold = true },
  } do
    vim.api.nvim_set_hl(0, group, spec)
  end
  vim.cmd 'hi StatusLine guibg=NONE ctermbg=NONE | hi StatusLineNC guibg=NONE ctermbg=NONE'
  -- The rounded borders keep floats readable without a fill.
  vim.cmd 'hi NormalFloat guibg=NONE | hi FloatBorder guibg=NONE | hi FloatTitle guibg=NONE'
  for _, group in ipairs {
    'DiagnosticFloatingError',
    'DiagnosticFloatingHint',
    'DiagnosticFloatingInfo',
    'DiagnosticFloatingOk',
    'DiagnosticFloatingWarn',
    'LineNr',
    'LineNrAbove',
    'LineNrBelow',
    'CursorLineNr',
    'CursorLineSign',
    'GitSignsAdd',
    'GitSignsChange',
    'GitSignsDelete',
    'GitSignsUntracked',
    'WinSeparator',
    'MiniClueTitle',
    'MiniPickBorderBusy',
    'MiniPickBorderText',
    'MiniPickPromptCaret',
    'MiniPickPromptPrefix',
  } do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    hl.bg, hl.ctermbg = nil, nil
    vim.api.nvim_set_hl(0, group, hl)
  end

  -- italic comments and strings
  for _, group in ipairs { 'Comment', 'SpecialComment', 'String', '@string' } do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    hl.italic = true
    vim.api.nvim_set_hl(0, group, hl)
  end

  -- Zenbones-style minimal rendering, approximated through base16: flatten
  -- the noisy groups to plain fg (identifiers share base08 with error
  -- diagnostics, so the palette alone can't do this). Strings keep their
  -- color and take zenbones' italic.
  if vim.startswith(theme.name or '', 'zenbones') then
    local fg = theme.palette.base05
    for _, group in ipairs { 'Identifier', 'Function', 'Type', 'Delimiter', '@variable', '@function', '@type', '@constructor', '@namespace', '@tag' } do
      vim.api.nvim_set_hl(0, group, { fg = fg })
    end
    for _, group in ipairs { 'Statement', 'Keyword', '@keyword' } do
      vim.api.nvim_set_hl(0, group, { fg = fg, bold = true })
    end
    for _, group in ipairs { 'String', '@string' } do
      vim.api.nvim_set_hl(0, group, { fg = theme.palette.base0B, italic = true })
    end
  end

  -- Plugins that paint their own highlights hang off ColorScheme, and setting a
  -- palette in place doesn't fire it.
  vim.api.nvim_exec_autocmds('ColorScheme', { pattern = vim.g.colors_name or '' })
end

-- Re-arm after every event instead of leaving one watch running for the
-- session: the write is an in-place truncate today, but a rename-based one
-- would leave the handle on an unlinked inode and the watch silently dead.
local function watch()
  local path = vim.uv.fs_realpath(vim.fn.stdpath 'config' .. '/lua/dotfiles/theme.lua')
  if not path then
    return
  end

  local handle = vim.uv.new_fs_event()
  if not handle then
    return
  end

  handle:start(path, {}, function()
    handle:stop()
    -- The callback runs on the loop thread, and fires more than once per write.
    -- Deferring gets us back on the main thread and coalesces the burst.
    vim.defer_fn(function()
      apply()
      watch()
    end, 50)
  end)
end

local function centered_window()
  local height = math.floor(0.6 * vim.o.lines)
  local width = math.floor(0.6 * vim.o.columns)
  return {
    anchor = 'NW',
    height = height,
    width = width,
    row = math.floor(0.5 * (vim.o.lines - height)),
    col = math.floor(0.5 * (vim.o.columns - width)),
    border = 'rounded',
  }
end

local function has_side_preview()
  return vim.o.columns >= 100
end

local function picker_box()
  local width = math.floor(0.8 * vim.o.columns)
  local height = math.floor(0.7 * vim.o.lines)
  return {
    width = width,
    height = height,
    row = math.floor(0.5 * (vim.o.lines - height)),
    col = math.floor(0.5 * (vim.o.columns - width)),
  }
end

local function list_window()
  if not has_side_preview() then
    return centered_window()
  end
  local box = picker_box()
  return {
    anchor = 'NW',
    height = box.height,
    width = math.floor(0.45 * box.width),
    row = box.row,
    col = box.col,
    border = 'rounded',
  }
end

local preview_win

local function show_preview()
  if not (preview_win and vim.api.nvim_win_is_valid(preview_win)) then
    return
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'wipe'
  vim.api.nvim_win_set_buf(preview_win, buf)
  local item = (MiniPick.get_picker_matches() or {}).current
  if item ~= nil then
    MiniPick.default_preview(buf, item, { line_position = 'center' })
  end
end

local function open_preview()
  if MiniPick.get_picker_opts().window.config ~= list_window or not has_side_preview() then
    return
  end
  local box, list = picker_box(), list_window()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'wipe'
  preview_win = vim.api.nvim_open_win(buf, false, {
    relative = 'editor',
    anchor = 'NW',
    height = box.height,
    width = box.width - list.width - 4,
    row = box.row,
    col = box.col + list.width + 2,
    border = 'rounded',
    style = 'minimal',
    focusable = false,
  })
  show_preview()
end

local function close_preview()
  if preview_win and vim.api.nvim_win_is_valid(preview_win) then
    vim.api.nvim_win_close(preview_win, true)
  end
  preview_win = nil
end

local function picker_page()
  return vim.api.nvim_win_get_height(MiniPick.get_picker_state().windows.main)
end

local function move_by(step)
  return function()
    local matches = MiniPick.get_picker_matches()
    local inds = matches and matches.all_inds or {}
    if #inds == 0 then
      return
    end
    local pos = 1
    for i, ind in ipairs(inds) do
      if ind == matches.current_ind then
        pos = i
        break
      end
    end
    local delta = type(step) == 'function' and step() or step
    local target = math.abs(delta) == 1 and (pos - 1 + delta) % #inds + 1 or math.max(1, math.min(#inds, pos + delta))
    MiniPick.set_picker_match_inds({ inds[target] }, 'current')
    show_preview()
  end
end

local function setup_pick()
  local pick = require 'mini.pick'
  pick.setup {
    mappings = {
      move_down = '',
      move_up = '',
      scroll_down = '',
      scroll_up = '',
      next_ctrl_j = { char = '<C-j>', func = move_by(1) },
      next_ctrl_n = { char = '<C-n>', func = move_by(1) },
      next_arrow = { char = '<Down>', func = move_by(1) },
      prev_ctrl_k = { char = '<C-k>', func = move_by(-1) },
      prev_ctrl_p = { char = '<C-p>', func = move_by(-1) },
      prev_arrow = { char = '<Up>', func = move_by(-1) },
      page_down = { char = '<C-f>', func = move_by(picker_page) },
      page_up = {
        char = '<C-b>',
        func = move_by(function()
          return -picker_page()
        end),
      },
    },
    window = { config = list_window },
  }
  require('mini.extra').setup()
  vim.ui.select = function(items, opts, on_choice)
    pick.ui_select(items, opts, on_choice, { window = { config = centered_window } })
  end

  local preview_group = vim.api.nvim_create_augroup('dotfiles-pick-preview', { clear = true })
  vim.api.nvim_create_autocmd('User', { group = preview_group, pattern = 'MiniPickStart', callback = open_preview })
  vim.api.nvim_create_autocmd('User', { group = preview_group, pattern = 'MiniPickMatch', callback = show_preview })
  vim.api.nvim_create_autocmd('User', { group = preview_group, pattern = 'MiniPickStop', callback = close_preview })

  local builtin, extra = pick.builtin, require('mini.extra').pickers
  local function map(lhs, rhs, desc)
    vim.keymap.set('n', lhs, rhs, { desc = desc })
  end

  map('<leader>ff', builtin.files, '[F]ind [F]iles')
  map('<leader>fg', builtin.grep_live, '[F]ind by [G]rep')
  map('<leader>fb', builtin.buffers, '[F]ind [B]uffers')
  map('<leader>fh', builtin.help, '[F]ind [H]elp')

  map('<leader>sh', builtin.help, '[S]earch [H]elp')
  map('<leader>sk', extra.keymaps, '[S]earch [K]eymaps')
  map('<leader>sf', builtin.files, '[S]earch [F]iles')
  map('<leader>ss', function()
    local names = vim.tbl_keys(pick.registry)
    table.sort(names)
    pick.start {
      source = {
        name = 'Pickers',
        items = names,
        choose = function(name)
          vim.schedule(pick.registry[name])
        end,
      },
      window = { config = centered_window },
    }
  end, '[S]earch [S]elect picker')
  map('<leader>sw', function()
    builtin.grep { pattern = vim.fn.expand '<cword>' }
  end, '[S]earch current [W]ord')
  map('<leader>sg', builtin.grep_live, '[S]earch by [G]rep')
  map('<leader>sd', extra.diagnostic, '[S]earch [D]iagnostics')
  map('<leader>sr', builtin.resume, '[S]earch [R]esume')
  map('<leader>sG', function()
    builtin.cli({ command = { 'git', 'ls-files', '--modified', '--others', '--exclude-standard', '--deduplicate' } }, { source = { name = 'Git status' } })
  end, '[S]earch [G]it status')
  map('<leader>s.', extra.oldfiles, '[S]earch Recent Files ("." for repeat)')
  map('<leader><leader>', builtin.buffers, '[ ] Find existing buffers')
  map('<leader>/', function()
    extra.buf_lines { scope = 'current' }
  end, '[/] Fuzzily search in current buffer')
  map('<leader>s/', function()
    extra.buf_lines { scope = 'all' }
  end, '[S]earch [/] in Open Files')
  map('<leader>sn', function()
    builtin.files(nil, { source = { cwd = vim.fn.stdpath 'config' } })
  end, '[S]earch [N]eovim files')
end

local function setup_clue()
  local clue = require 'mini.clue'
  clue.setup {
    triggers = {
      { mode = 'n', keys = '<Leader>' },
      { mode = 'x', keys = '<Leader>' },
      { mode = 'n', keys = 'g' },
      { mode = 'x', keys = 'g' },
      { mode = 'n', keys = "'" },
      { mode = 'n', keys = '`' },
      { mode = 'x', keys = "'" },
      { mode = 'x', keys = '`' },
      { mode = 'n', keys = '"' },
      { mode = 'x', keys = '"' },
      { mode = 'i', keys = '<C-r>' },
      { mode = 'c', keys = '<C-r>' },
      { mode = 'n', keys = '<C-w>' },
      { mode = 'n', keys = 'z' },
      { mode = 'x', keys = 'z' },
    },
    clues = {
      { mode = 'n', keys = '<Leader>s', desc = '+[S]earch' },
      { mode = 'n', keys = '<Leader>t', desc = '+[T]oggle' },
      { mode = 'n', keys = '<Leader>h', desc = '+Git [H]unk' },
      { mode = 'x', keys = '<Leader>h', desc = '+Git [H]unk' },
      { mode = 'n', keys = '<Leader>f', desc = '+[F]ind' },
      { mode = 'n', keys = '<Leader>c', desc = '+[C]ode' },
      clue.gen_clues.builtin_completion(),
      clue.gen_clues.g(),
      clue.gen_clues.marks(),
      clue.gen_clues.registers(),
      clue.gen_clues.windows(),
      clue.gen_clues.z(),
    },
    window = {
      delay = 0,
      config = { width = 'auto', border = 'rounded' },
    },
  }
end

local function statusline_filename()
  local name = vim.fn.expand '%:~:.'
  if name == '' then
    name = '[No Name]'
  end
  if vim.bo.modified then
    name = name .. ' [+]'
  end
  if vim.bo.readonly or not vim.bo.modifiable then
    name = name .. ' [-]'
  end
  return name
end

local function setup_statusline()
  local statusline = require 'mini.statusline'
  statusline.setup {
    content = {
      active = function()
        local mode, mode_hl = statusline.section_mode {}
        return statusline.combine_groups {
          { hl = mode_hl, strings = { mode:upper() } },
          {
            hl = 'MiniStatuslineDevinfo',
            strings = {
              statusline.section_git { trunc_width = 40 },
              statusline.section_diff { trunc_width = 75 },
              statusline.section_diagnostics { trunc_width = 75 },
            },
          },
          '%<',
          { hl = 'MiniStatuslineFilename', strings = { statusline_filename() } },
          '%=',
          { hl = 'MiniStatuslineFileinfo', strings = { statusline.section_fileinfo { trunc_width = 120 } } },
          { hl = 'MiniStatuslineDevinfo', strings = { '%P' } },
          { hl = mode_hl, strings = { '%l:%v' } },
        }
      end,
    },
  }
  vim.o.laststatus = 3
end

require('mini.ai').setup { n_lines = 500 }
require('mini.surround').setup()
require('mini.icons').setup()

apply()
watch()

setup_pick()
setup_clue()
setup_statusline()
