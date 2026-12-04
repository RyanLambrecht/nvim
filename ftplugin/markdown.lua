-- ftplugin/markdown.lua
local buf = vim.api.nvim_get_current_buf()

local function patch_find()
  if vim.g.snacks_math_toggle_patched then
    return
  end
  vim.g.snacks_math_toggle_patched = true
  local doc = Snacks.image.doc
  local orig = doc.find
  doc.find = function(b, cb, opts)
    return orig(b, function(matches)
      if vim.b[b].snacks_math_off then
        matches = vim.tbl_filter(function(m)
          return m.type ~= 'math'
        end, matches)
      end
      cb(matches)
    end, opts)
  end
end

vim.keymap.set('n', '<localleader>Ti', function()
  patch_find()
  vim.b[buf].snacks_math_off = not vim.b[buf].snacks_math_off
  -- poke the inline renderer so it re-scans immediately
  pcall(vim.api.nvim_exec_autocmds, 'BufWinEnter', {
    group = 'snacks.image.inline.' .. buf,
    buffer = buf,
  })
  vim.notify('LaTeX rendering ' .. (vim.b[buf].snacks_math_off and 'off' or 'on'))
end, { buffer = buf, desc = 'Toggle LaTeX rendering' })
