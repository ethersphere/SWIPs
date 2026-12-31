-- Pandoc filter for SWIPs and SRCs written in Markdown.
-- Used by md2pdf.sh together with swip.latex. Needs pandoc 3 or newer.
--
-- 1. Writes the date of the release out in words ("30 December 2026").
-- 2. Takes the title line at the top out of the text and moves the other
--    headings up one level. The title comes from the header. A title line
--    that says something else is set as the title of the first page, while
--    the header's title stays in the table and the running head.
-- 3. Sets tables in the look of the template. The number of dashes under
--    each column head gives the relative width of that column.

local months = { 'January', 'February', 'March', 'April', 'May', 'June', 'July',
                 'August', 'September', 'October', 'November', 'December' }

function Meta(meta)
  local d = meta.updated or meta.created
  if d then
    local y, m, day = pandoc.utils.stringify(d):match('^(%d%d%d%d)-(%d%d)-(%d%d)$')
    if y and months[tonumber(m)] then
      meta.swipdate = string.format('%d %s %s', tonumber(day), months[tonumber(m)], y)
    end
  end
  return meta
end

local function latex(blocks)
  local s = pandoc.write(pandoc.Pandoc(blocks), 'latex')
  return (s:gsub('%s+$', ''))
end

local function row(cells, head)
  local t = {}
  for _, cell in ipairs(cells) do
    local s = latex(cell.contents)
    if head and s ~= '' then s = '\\swipth{' .. s .. '}' end
    t[#t + 1] = s
  end
  return table.concat(t, ' & ') .. ' \\\\'
end

function Table(tbl)
  if not FORMAT:match('latex') then return nil end
  local n = #tbl.colspecs
  local widths, total = {}, 0
  for i, spec in ipairs(tbl.colspecs) do
    local w = spec[2]
    if type(w) ~= 'number' or w <= 0 then w = 1 / n end
    widths[i] = w
    total = total + w
  end
  local pct, sum = {}, 0
  for i, w in ipairs(widths) do
    pct[i] = math.floor(100 * w / total + 0.5)
    sum = sum + pct[i]
  end
  pct[n] = pct[n] + (100 - sum)

  local out = { '\\begin{swiptable}{' .. table.concat(pct, ',') .. '}', '\\swiptoprule' }
  for _, r in ipairs(tbl.head.rows) do out[#out + 1] = row(r.cells, true) end
  out[#out + 1] = '\\swipheadrule\\endhead'
  local rows = {}
  for _, body in ipairs(tbl.bodies) do
    for _, r in ipairs(body.body) do rows[#rows + 1] = row(r.cells, false) end
  end
  for i, r in ipairs(rows) do
    out[#out + 1] = r
    out[#out + 1] = (i < #rows) and '\\swiprowrule' or '\\swipendrule'
  end
  out[#out + 1] = '\\end{swiptable}'
  return pandoc.RawBlock('latex', table.concat(out, '\n'))
end

function Pandoc(doc)
  local top, first = 0, nil
  for i, b in ipairs(doc.blocks) do
    if b.t == 'Header' then
      if not first then first = i end
      if b.level == 1 then top = top + 1 end
    end
  end
  -- a single level-1 heading that comes before all others is the title line
  if top == 1 and first and doc.blocks[first].level == 1 then
    local m = doc.meta
    local series = m.src and 'SRC' or 'SWIP'
    local plain = series .. '-' .. pandoc.utils.stringify(m.src or m.swip or '') ..
                  ': ' .. pandoc.utils.stringify(m.title or '')
    if pandoc.utils.stringify(doc.blocks[first].content) ~= plain then
      m.fulltitle = pandoc.MetaInlines(doc.blocks[first].content)
      doc.meta = m
    end
    doc.blocks:remove(first)
    doc.blocks = doc.blocks:walk({
      Header = function(h)
        h.level = math.max(1, h.level - 1)
        return h
      end
    })
  end
  return doc
end
