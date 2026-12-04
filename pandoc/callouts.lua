local colors = {
  note = 'blue!60!black',
  tip = 'green!50!black',
  important = 'violet',
  warning = 'orange!80!black',
  caution = 'red!70!black',
}

function BlockQuote(el)
  if not FORMAT:match 'latex' then
    return
  end
  local first = el.content[1]
  if not first or (first.t ~= 'Para' and first.t ~= 'Plain') then
    return
  end

  local tag = pandoc.utils.stringify(first.content[1] or ''):match '^%[!(%a+)%]$'
  if not tag then
    return
  end
  local kind = tag:lower()
  local color = colors[kind] or 'gray'

  table.remove(first.content, 1) -- drop the [!TIP] marker
  local nxt = first.content[1]
  if nxt and (nxt.t == 'SoftBreak' or nxt.t == 'Space' or nxt.t == 'LineBreak') then
    table.remove(first.content, 1)
  end

  local title = (kind:gsub('^%l', string.upper))
  local out = {
    pandoc.RawBlock('latex', string.format('\\begin{tcolorbox}[breakable,colback=%s!6,colframe=%s,title={%s}]', color, color, title)),
  }
  for _, b in ipairs(el.content) do
    table.insert(out, b)
  end
  table.insert(out, pandoc.RawBlock('latex', '\\end{tcolorbox}'))
  return out
end
