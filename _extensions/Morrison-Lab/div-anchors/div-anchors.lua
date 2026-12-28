-- div-anchors.lua
-- Registers a JavaScript dependency that adds visual URL anchor links
-- to theorem and proof divs for HTML and RevealJS output, similarly to the
-- `anchor-sections` option for headings.
--
-- This approach uses JavaScript rather than a Lua AST filter because
-- Quarto processes theorem divs as custom AST nodes that are not visible
-- to Lua element filters at extension filter time.
--
-- The one exception is a callout, which this filter can see. A callout with a
-- title and no id gets one made from its title, as Pandoc makes one for a
-- heading, so its anchor has something to point to.

-- Make an id from a callout's title, or return nil when the title holds no
-- letter. Like Pandoc's heading ids, it starts at the first letter, which also
-- keeps it apart from the `callout-1` ids Quarto gives folded callouts.
local function title_id(title)
  local text = pandoc.text.lower(pandoc.utils.stringify(title))
  text = text:gsub("[%c%s]+", "-"):gsub("[^%w_.\128-\255-]", "")
  text = text:gsub("^[^%a\128-\255]+", ""):gsub("-+", "-"):gsub("-$", "")
  if text ~= "" then
    return "callout-" .. text
  end
end

-- The ids in the document, so that a made one repeats none of them.
local used = {}

local function note_id(el)
  local attr = el.attr
  if attr and attr.identifier ~= "" then
    used[attr.identifier] = true
  end
end

-- Whether a callout is only the frame around an element with its own link:
-- one that callouty-theorem made from a theorem, proof or float (its classes
-- start with `callouty-`), or one whose body opens with a div that has an id.
local function frames_element(callout)
  for _, class in ipairs(callout.attr.classes) do
    if class:find("^callouty%-") then
      return true
    end
  end
  local first = pandoc.Blocks(callout.content)[1]
  return first ~= nil and first.t == "Div" and first.identifier ~= ""
end

-- Give a titled callout without an id one. A repeated title gets `-1`, `-2`
-- and so on, as a repeated heading does.
local function add_callout_id(callout)
  if not quarto.doc.isFormat("html:js") or quarto.doc.isFormat("revealjs") then
    return nil
  end
  if callout.attr.identifier ~= "" or callout.title == nil
     or frames_element(callout) then
    return nil
  end
  local base = title_id(callout.title)
  if base == nil then
    return nil
  end
  local id, n = base, 0
  while used[id] do
    n = n + 1
    id = base .. "-" .. n
  end
  used[id] = true
  callout.attr.identifier = id
  return callout
end

local function add_dependency(meta)
  if quarto.doc.isFormat("html") or quarto.doc.isFormat("revealjs") then
    quarto.doc.addHtmlDependency({
      name = "div-anchors",
      version = "1.4.0",
      scripts = {
        { path = "div-anchors.js" }
      },
      stylesheets = {
        { path = "div-anchors.css" }
      }
    })
  end
  return meta
end

-- Quarto sees a callout only in a filter's own handler, not in `doc:walk`,
-- so the ids are read in one pass and added in the next. That one runs from
-- the top down, so repeated titles are numbered in document order.
return {
  {
    Meta = add_dependency,
    Div = note_id,
    Header = note_id,
    Span = note_id,
    Link = note_id,
    Image = note_id,
    Code = note_id,
    CodeBlock = note_id,
    Table = note_id,
    Figure = note_id,
    Callout = note_id
  },
  { traverse = "topdown", Callout = add_callout_id }
}
