-- autocmd.lua
-- Create a shared augroup to prevent duplicate autocmd triggers on config reload
local config_group = vim.api.nvim_create_augroup('UserCustomConfig', { clear = true })

-- 1. Filetype-specific wrap behavior
vim.api.nvim_create_autocmd('FileType', {
  group = config_group,
  pattern = {
    'c',
    'cpp',
    'python',
    'javascript',
    'typescript',
    'lua',
    'go',
    'rust',
    'ruby',
    'php',
    'markdown',
    'java',
  },
  callback = function()
    vim.opt_local.wrap = false
  end,
})

-- 2. LuaSnip LaTeX snippets setup
-- Safely initialize snippets on markdown filetype without using 'once = true'
vim.api.nvim_create_autocmd('FileType', {
  group = config_group,
  pattern = { 'markdown' },
  callback = function()
    local ok, luasnip_latex = pcall(require, 'luasnip-latex-snippets')
    if ok then
      luasnip_latex.setup { use_treesitter = true }
    end
  end,
})

-- (PDF rendering lives in lua/custom/render.lua)

-- 3. Statusline override for non-picker floating windows
-- Excludes prompt / picker buffers to avoid breaking UI height calculations in snacks.picker
vim.api.nvim_create_autocmd('WinEnter', {
  group = config_group,
  callback = function()
    local win = vim.api.nvim_get_current_win()
    local config = vim.api.nvim_win_get_config(win)

    if config.relative ~= '' then
      local buf = vim.api.nvim_win_get_buf(win)
      local buftype = vim.bo[buf].buftype

      -- Avoid mutating prompt windows, pickers, or floating inputs
      if buftype ~= 'prompt' and buftype ~= 'nofile' then
        vim.wo[win].statusline = ' '
      end
    end
  end,
})

-- 4. Highlight on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = config_group,
  callback = function()
    vim.hl.hl_op()
  end,
})

-- 5. Buffer-local color column toggle
local function toggle_colorcol()
  local cur_cc = vim.opt_local.colorcolumn:get()

  if #cur_cc == 0 then
    vim.opt_local.colorcolumn = '80'
    vim.notify('Color column enabled (80)', vim.log.levels.INFO)
  else
    vim.opt_local.colorcolumn = ''
    vim.notify('Color column disabled', vim.log.levels.INFO)
  end
end

vim.keymap.set('n', '<leader>Tc', toggle_colorcol, { desc = 'Toggle color column (80)' })

-- Hypothetically kill stray servers
vim.api.nvim_create_autocmd('UILeave', {
  callback = function()
    if #vim.api.nvim_list_uis() == 0 then
      vim.schedule(function()
        vim.cmd 'silent! wall | qa!'
      end)
    end
  end,
})

vim.filetype.add {
  extension = {
    gohtml = 'gohtmltmpl',
  },
}

-- so treesitter uses the gotmpl parser for this filetype
vim.treesitter.language.register('gotmpl', 'gohtmltmpl')

vim.api.nvim_create_autocmd('ColorScheme', {
  callback = function()
    vim.api.nvim_set_hl(0, 'SpellBad', { undercurl = true, sp = '#ff6e6e' })
    vim.api.nvim_set_hl(0, 'SpellCap', { undercurl = true, sp = '#f1ff5e' })
    vim.api.nvim_set_hl(0, 'SpellRare', { undercurl = true, sp = '#bd5eff' })
    vim.api.nvim_set_hl(0, 'SpellLocal', { undercurl = true, sp = '#5ef1ff' })
  end,
})
