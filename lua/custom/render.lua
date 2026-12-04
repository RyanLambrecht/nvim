-- lua/custom/render.lua
-- PDF rendering for markdown / tex buffers.
--   markdown -> pandoc (xelatex) with callout filter (config/pandoc/)
--   tex      -> latexmk (xelatex), same as vimtex would produce
-- Plus a live-preview toggle (markdown only): recompiles to /tmp on every
-- save and lets Skim auto-reload.
--
-- Usage: require('custom.render').setup()
--
-- Keymaps (buffer-local):
--   <localleader>rp  preview as PDF (/tmp)
--   <localleader>rP  preview as PDF (same dir as source)
--   <localleader>rl  toggle live preview (markdown only)

local M = {}

-- Opens a PDF in Skim on macOS, otherwise the default opener.
local function open_pdf(out)
  if vim.fn.has 'mac' == 1 then
    vim.fn.jobstart { 'open', '-a', 'Skim', out }
  else
    vim.fn.jobstart { 'xdg-open', out }
  end
end

-- Runs the right compiler for `ft`. Returns the job id.
-- on_done(code, output_lines, tool_name) is called when the job exits.
local function compile(file, ft, out, on_done)
  local lines = {}

  local cmd
  if ft == 'markdown' then
    local dir = vim.fn.stdpath 'config' .. '/pandoc/'
    cmd = {
      'pandoc',
      file,
      '-o',
      out,
      '--pdf-engine=xelatex',
      '--lua-filter=' .. dir .. 'callouts.lua',
      '-H',
      dir .. 'header.tex',
    }
  else
    -- latexmk names the PDF after the source file, which matches `out`
    cmd = {
      'latexmk',
      '-xelatex',
      '-interaction=nonstopmode',
      '-halt-on-error',
      '-outdir=' .. vim.fn.fnamemodify(out, ':h'),
      file,
    }
  end

  local function collect(_, data)
    if data then
      for _, line in ipairs(data) do
        if line ~= '' then
          table.insert(lines, line)
        end
      end
    end
  end

  return vim.fn.jobstart(cmd, {
    cwd = vim.fn.fnamemodify(file, ':p:h'), -- so relative image/include paths resolve
    stdout_buffered = true,
    stderr_buffered = true,
    on_stdout = collect, -- latexmk reports errors on stdout
    on_stderr = collect,
    on_exit = function(_, code)
      on_done(code, lines, cmd[1])
    end,
  })
end

local function notify_failure(tool, lines)
  -- latexmk logs are long; show the tail
  local tail = vim.list_slice(lines, math.max(1, #lines - 30))
  vim.notify(tool .. ' failed:\n' .. table.concat(tail, '\n'), vim.log.levels.ERROR)
end

-- Live preview state: only one buffer can be live at a time.
local live = { buf = nil, job = nil, pending = false, opened = false, errored = false }
local live_group = vim.api.nvim_create_augroup('UserLivePreview', { clear = true })

local live_compile

local function live_off()
  vim.api.nvim_clear_autocmds { group = live_group }
  if live.job then
    local job = live.job
    live.job = nil -- clear first so the exit callback ignores this job
    pcall(vim.fn.jobstop, job)
  end
  live.buf, live.pending, live.opened, live.errored = nil, false, false, false
end

live_compile = function()
  local buf = live.buf
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  -- A compile is already running: queue exactly one rerun for when it ends.
  if live.job then
    live.pending = true
    return
  end

  local file = vim.api.nvim_buf_get_name(buf)
  local out = '/tmp/' .. vim.fn.fnamemodify(file, ':t:r') .. '.pdf'
  -- Compile to a temp name, then rename over `out`. The rename is atomic, so
  -- Skim never sees a half-written PDF.
  local tmp = (out:gsub('%.pdf$', '.tmp.pdf'))

  local id
  id = compile(file, 'markdown', tmp, function(code, lines, tool)
    if live.job ~= id then
      return -- toggled off (or switched buffers) while this was running
    end
    live.job = nil

    if code == 0 then
      vim.uv.fs_rename(tmp, out)
      live.errored = false
      if not live.opened then
        live.opened = true
        open_pdf(out)
      end
    elseif not live.errored then
      -- Report once; stay quiet until a compile succeeds again
      live.errored = true
      notify_failure(tool, lines)
    end

    if live.pending then
      live.pending = false
      live_compile()
    end
  end)
  live.job = id
end

local function live_on(buf)
  live_off()
  live.buf = buf
  vim.api.nvim_create_autocmd('BufWritePost', {
    group = live_group,
    buffer = buf,
    callback = live_compile,
  })
  vim.api.nvim_create_autocmd('BufWipeout', {
    group = live_group,
    buffer = buf,
    callback = live_off,
  })
  live_compile()
end

local function live_toggle()
  local buf = vim.api.nvim_get_current_buf()
  if live.buf == buf then
    live_off()
    vim.notify 'Live preview: OFF'
  else
    local prev = live.buf and vim.fn.fnamemodify(vim.api.nvim_buf_get_name(live.buf), ':t')
    live_on(buf)
    vim.notify('Live preview: ON' .. (prev and (' (off for ' .. prev .. ')') or ''))
  end
end

function M.setup()
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('UserRender', { clear = true }),
    pattern = { 'markdown', 'tex' },
    callback = function(args)
      local ft = vim.bo[args.buf].filetype

      local function render_pdf(out)
        compile(vim.fn.expand '%:p', ft, out, function(code, lines, tool)
          if code == 0 then
            open_pdf(out)
          else
            notify_failure(tool, lines)
          end
        end)
      end

      vim.keymap.set('n', '<localleader>rp', function()
        render_pdf('/tmp/' .. vim.fn.expand '%:t:r' .. '.pdf')
      end, { buffer = args.buf, desc = 'Preview as PDF (tmp)' })

      vim.keymap.set('n', '<localleader>rP', function()
        render_pdf(vim.fn.expand '%:p:r' .. '.pdf')
      end, { buffer = args.buf, desc = 'Preview as PDF (same dir)' })

      if ft == 'markdown' then
        vim.keymap.set('n', '<localleader>rl', live_toggle, { buffer = args.buf, desc = 'Toggle live PDF preview' })
      end
    end,
  })
end

return M
