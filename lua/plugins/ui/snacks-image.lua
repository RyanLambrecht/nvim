-- lua/plugins/ui/snacks-image.lua
---@type LazySpec
return {
  'folke/snacks.nvim',
  opts = {
    image = {
      enabled = true,
      doc = { enabled = true, inline = true, float = true },
      math = { enabled = true },
    },
  },
}
