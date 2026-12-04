local ls = require 'luasnip'
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
--local fmt = require('luasnip.extras.fmt').fmt

return {
  s('texln', {
    t '$',
    i(1, '...'),
    t '$',
    i(2, ''),
    t '  ',
  }),
  s('pd', {
    t '\\partial ',
  }),
  s('iint', {
    t '\\iint_R ',
  }),
  s('iiint', {
    t '\\iiint_E ',
  }),
  s('from', {
    t '_{',
    i(1, '...'),
    t '}',
  }),
  s('br', {
    t '\\{',
    i(1, '...'),
    t '\\}',
  }),
  s('pmod', {
    t '\\pmod{',
    i(1, '...'),
    t '}',
  }),
  s('totient', {
    t '\\phi(',
    i(1, '...'),
    t ')',
  }),
  s('order', {
    t 'ord_',
    i(1, 'a'),
    t '(',
    i(2, '...'),
    t ')',
  }),
  s('tilde', {
    t '\\tilde{',
    i(1, ''),
    t '}',
  }),
  s('integer', {
    t '\\mathbb{Z}',
  }),
  s('real', {
    t '\\mathbb{R}',
  }),
  s('equiv', {
    t '\\equiv',
  }),
  s('natural', {
    t '\\mathbb{N}',
  }),
  s('inf', {
    t '\\infty',
  }),
  s('iint', {
    t '\\iint_R ',
  }),
  s('product', {
    t '\\prod_{',
    i(1, ''),
    t '}^{',
    i(2, ''),
    t '}',
  }),
  s('lim', {
    t '\\lim_{',
    i(1, 'a'),
    t ' \\rightarrow ',
    i(1, 'b'),
    t '}',
  }),
  s('abs', {
    t '|',
    i(1, '...'),
    t '|',
  }),
  s('text', {
    t '\\text{',
    i(1, ''),
    t '}',
  }),
  s('evalbracket', {
    t '[',
    i(3, '...'),
    t ']_{',
    i(1, 'a'),
    t '}^{',
    i(2, 'b'),
    t '}',
  }),
  s('laplace', {
    t '\\mathcal{L}',
  }),
  s('rightarrow', {
    t '\\rightarrow',
  }),
  s('texx', {
    t '$$',
    i(1, '...'),
    t '$$  ',
  }),
  s('rational', {
    t '\\mathbb{Q}',
  }),
  s('sqrt', {
    t '\\sqrt{',
    i(1, '...'),
    t '}',
  }),
  s('powerset', {
    t '\\mathcal{P}()',
    i(1, '...'),
    t '}',
  }),
  s('complex', {
    t '\\mathbb{C}',
  }),
  s('calligraphic', {
    t '\\mathcal{O}',
  }),
}
