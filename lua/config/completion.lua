local M = {}

local kinds = {
  ['function'] = 'Function', ['function.method'] = 'Method', variable = 'Variable',
  ['variable.parameter'] = 'Parameter', ['variable.member'] = 'Field', property = 'Field',
  type = 'Type', constant = 'Constant', keyword = 'Keyword', module = 'Module',
}

local function kind(item)
  local ts = vim.treesitter
  local captures = ts.get_captures and ts.get_captures(item.buf, { item.row, item.col })
    or ts.get_captures_at_pos(item.buf, item.row, item.col) -- Neovim 0.12
  for i = #captures, 1, -1 do
    local name = captures[i].capture
    local label = kinds[name] or kinds[name:match('^[^.]+%.[^.]+')] or kinds[name:match('^[^.]+')]
    if label then return label end
  end
  return 'Text'
end

function M.words(findstart, base)
  if findstart == 1 then
    local before = vim.api.nvim_get_current_line():sub(1, vim.fn.col('.') - 1)
    local start = vim.fn.match(before, [[\k\+$]])
    return start >= 0 and start or -2
  end
  if base == '' then return {} end

  local pattern = (base:find('%u') and [[\C]] or [[\c]]) .. [[\<\V]] .. vim.fn.escape(base, '\\') .. [[\m\k\+]]
  local pool, seen = {}, {}
  local deadline = vim.uv.hrtime() + 25e6 -- Don't stall typing to search a large project.
  local function scan(buf, first, last)
    for row = first, last, 128 do
      if #pool >= 64 or vim.uv.hrtime() >= deadline or vim.fn.complete_check() ~= 0 then return end
      for _, m in ipairs(vim.fn.matchbufline(buf, pattern, row, math.min(row + 127, last))) do
        if not seen[m.text] then
          seen[m.text] = true
          pool[#pool + 1] = { word = m.text, buf = buf, row = m.lnum - 1, col = m.byteidx }
          if #pool >= 64 then return end
        end
      end
    end
  end
  local buf = vim.api.nvim_get_current_buf()
  local first = math.max(1, vim.fn.line('.') - 64)
  scan(buf, first, vim.api.nvim_buf_line_count(buf))
  scan(buf, 1, first - 1)
  for _, other in ipairs(vim.api.nvim_list_bufs()) do
    if other ~= buf and vim.api.nvim_buf_is_loaded(other) and vim.bo[other].buflisted and vim.bo[other].buftype == '' then
      scan(other, 1, vim.api.nvim_buf_line_count(other))
    end
  end

  local words = {}
  for _, item in ipairs(vim.list_slice(vim.fn.matchfuzzy(pool, base, { key = 'word' }), 1, 5)) do
    local ok, label = pcall(kind, item)
    label = ok and label or 'Text'
    local icon_name = ({ Parameter = 'variable', Type = 'class' })[label] or label:lower()
    local icon, hl = MiniIcons.get('lsp', icon_name)
    words[#words + 1] = { word = item.word, kind = icon, kind_hlgroup = hl, menu = label }
  end
  return { words = words, refresh = 'always' }
end

return M
