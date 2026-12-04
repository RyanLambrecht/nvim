---@type LazySpec
return {
  'danymat/neogen',
  cmd = 'Neogen',
  ft = 'c',
  keys = {
    {
      '<localleader>ng',
      function()
        require('neogen').generate()
      end,
      desc = '[N]eogen [G]enerate doc',
    },
  },
  opts = { snippet_engine = 'luasnip' },
}
