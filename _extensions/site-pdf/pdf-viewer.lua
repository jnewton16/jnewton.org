local function escape(s)
  return (s:gsub('&','&amp;'):gsub('"','&quot;'):gsub('<','&lt;'):gsub('>','&gt;'))
end
local function encode(s)
  return (s:gsub('([^%w%-_%.~])', function(c) return string.format('%%%02X', string.byte(c)) end))
end
return {
  ['pdf-viewer'] = function(args, kwargs)
    if not quarto.doc.is_format('html') then return pandoc.Null() end
    local path = pandoc.utils.stringify(args[1] or '')
    local prefix = args[2] and pandoc.utils.stringify(args[2]) or '.'
    if path == '' or path:sub(1,1) == '/' or path:find('..',1,true) or path:find(':',1,true) then
      error('pdf-viewer expects a project-relative PDF path')
    end
    if prefix ~= '.' and not prefix:match('^[./]+$') then error('Invalid root prefix') end
    local title = kwargs.title and pandoc.utils.stringify(kwargs.title) or 'PDF document'
    local src = prefix .. '/pdfjs/web/viewer.html?file=' .. encode('../../' .. path) .. '#pagemode=none&zoom=page-width'
    return pandoc.RawBlock('html', '<iframe class="pdf-viewer" src="' .. escape(src) .. '" title="' .. escape(title) .. '" loading="lazy" allowfullscreen></iframe>')
  end
}
