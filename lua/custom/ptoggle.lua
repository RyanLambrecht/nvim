-- lua/custom/ptoggle.lua
local M = {}
local file = vim.fn.stdpath 'state' .. '/toggles.json'

local function read()
  local f = io.open(file, 'r')
  if not f then
    return {}
  end
  local ok, data = pcall(vim.json.decode, f:read '*a')
  f:close()
  return ok and type(data) == 'table' and data or {}
end

local function write(t)
  local f = io.open(file, 'w')
  if f then
    f:write(vim.json.encode(t))
    f:close()
  end
end

--- Wrap an existing Snacks toggle so its state is saved on every change
--- and restored now. `restore` overrides how the saved state is applied.
---@param id string
---@param toggle snacks.toggle.Class
---@param restore? fun(state: boolean)
function M.persist(id, toggle, restore)
  local orig = toggle.opts.set
  toggle.opts.set = function(state)
    orig(state)
    local t = read()
    t[id] = state
    write(t)
  end
  local saved = read()[id]
  if saved ~= nil then
    (restore or orig)(saved)
  end
  return toggle
end

--- Persisted version of Snacks.toggle.option, restored globally
--- (the preset itself only sets the local value).
function M.option(id, name, opts)
  opts = opts or {}
  local on, off = opts.on, opts.off
  if on == nil then
    on = true
  end
  if off == nil then
    off = false
  end
  local toggle = Snacks.toggle.option(name, vim.tbl_extend('force', opts, { name = opts.name or name }))
  return M.persist(id, toggle, function(state)
    vim.o[name] = state and on or off
  end)
end

return M
