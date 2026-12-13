local M = {}
vim.g.netrw_liststyle = 3 -- expandable tree
vim.g.netrw_banner = 0
vim.g.netrw_winsize = -40 -- columns, not a percentage
vim.g.netrw_list_hide = [[\(^\|\s\s\)\zs\.\S\+]] -- same pattern netrw's gh toggles

local tree_guides = [[^\%([|│] \)*]]
local function align_tree_cursor()
  if vim.w.netrw_liststyle ~= 3 or vim.fn.mode() ~= 'n' then return end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  if vim.api.nvim_get_current_line() == '../' and row < vim.api.nvim_buf_line_count(0) then
    row, col = row + 1, 0
    vim.api.nvim_win_set_cursor(0, { row, col })
  end
  -- Align on arrival, but leave horizontal motions within a filename alone.
  if vim.w.dotfiles_tree_row == row then return end
  vim.w.dotfiles_tree_row = row
  local start = vim.fn.matchend(vim.api.nvim_get_current_line(), tree_guides)
  if col ~= start then vim.api.nvim_win_set_cursor(0, { row, start }) end
end

-- Insert the icon after the tree guides without changing netrw's filename text.
local ns = vim.api.nvim_create_namespace 'dotfiles-netrw-icons'
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'netrw',
  callback = function(ev)
    vim.w.dotfiles_tree_row = nil
    if not vim.b[ev.buf].dotfiles_tree_cursor then
      vim.b[ev.buf].dotfiles_tree_cursor = vim.api.nvim_create_autocmd('CursorMoved', { buffer = ev.buf, callback = align_tree_cursor })
    end
    if vim.b[ev.buf].netrw_icons_pending then return end
    local win, buf = vim.api.nvim_get_current_win(), ev.buf
    vim.b[buf].netrw_icons_pending = true
    -- netrw fires FileType while it is still rebuilding the listing.
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(buf) then return end
      vim.b[buf].netrw_icons_pending = nil
      vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
      if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= buf or vim.w[win].netrw_liststyle ~= 3 then return end
      vim.wo[win].conceallevel = 2
      vim.wo[win].concealcursor = 'nvic'
      for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        if line == '../' then
          -- netrw uses this row to resolve paths; hide it without editing the listing.
          vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, { conceal_lines = '' })
        elseif vim.g.have_nerd_font and line ~= '' and line:sub(1, 1) ~= '"' then
          local col = vim.fn.matchend(line, tree_guides)
          local name = line:sub(col + 1):gsub('@\t.*$', '')
          local kind = vim.endswith(name, '/') and 'directory' or 'file'
          local icon, hl = MiniIcons.get(kind, (name:gsub('[/@*=|]$', '')))
          vim.api.nvim_buf_set_extmark(buf, ns, i - 1, col, { virt_text = { { icon .. ' ', hl } }, virt_text_pos = 'inline' })
        end
      end
      vim.api.nvim_win_call(win, align_tree_cursor)
    end)
  end,
})

function M.focus()
  local win = vim.fn.bufwinid(vim.t.netrw_lexbufnr or -1)
  if win == -1 then vim.cmd.Lexplore() else vim.api.nvim_set_current_win(win) end
end

local function select_child(name)
  -- Match a direct child literally, allowing netrw's executable/symlink suffix.
  local pattern = [[\C^[|│] \zs\V]] .. vim.fn.escape(name, '\\') .. [[\m\%([*=|]\|@\%(\t.*\)\?\)\?$]]
  if vim.fn.search(pattern, 'cw') == 0 and vim.startswith(name, '.') then
    vim.cmd.normal { 'gh', bang = false }
    vim.fn.search(pattern, 'cw')
  end
end

function M.up()
  local root = vim.w.netrw_treetop
  if vim.w.netrw_liststyle ~= 3 or not root then return end
  if root:match('^%a+://') then return vim.cmd.normal { '-', bang = false } end
  root = vim.fs.normalize(root, { expand_env = false })
  local parent = vim.fs.dirname(root)
  if not parent or root == parent then return end
  -- Reuse this tree's expanded branches instead of opening a fresh explorer.
  vim.fn['netrw#LocalBrowseCheck'](parent)
  select_child(vim.fs.basename(root) .. '/')
end

function M.reveal()
  local file = vim.bo.buftype == '' and vim.api.nvim_buf_get_name(0) or ''
  if file == '' then return M.focus() end
  -- Reopen at the file's parent. :Ntree in a Lexplore sidebar can replace the editor window.
  if vim.fn.bufwinid(vim.t.netrw_lexbufnr or -1) ~= -1 then vim.cmd.Lexplore() end
  vim.fn['netrw#Lexplore'](0, 0, vim.fs.dirname(file))
  select_child(vim.fs.basename(file))
end

return M
