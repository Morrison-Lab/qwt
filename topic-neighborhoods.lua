-- Put "how this page connects" diagrams on a page, from a JSON file another
-- site publishes (Morrison-Lab/csci201, topic map follow-up): under the
-- page's title, the topics the page builds on; at its end, the topics that
-- build on it.
--
-- A course site that maps how its topics build on each other publishes, for
-- each notes page that teaches one of its topics, Mermaid diagrams of that
-- page's topics and the topics just before and after them.
-- csci201's tools/course_connections.py writes such a file,
-- topic-neighborhoods.json:
--
--   { "map": "<URL of the course's full topic map>",
--     "title": "<the course's name>",
--     "before": { "<absolute URL of a notes page>": "<Mermaid text>", ... },
--     "after": { "<absolute URL of a notes page>": "<Mermaid text>", ... },
--     "key": { "before": { "<page URL>": "<key sentences>", ... },
--              "after": { "<page URL>": "<key sentences>", ... } },
--     "alt": { "before": { "<page URL>": "<text alternative>", ... },
--              "after": { "<page URL>": "<text alternative>", ... } } }
--
-- A page missing from `before` or `after` gets no diagram there.
-- `key` is optional: the sentences that say what a diagram's arrows and
-- colors mean, printed after the box's own sentence, since a figure whose
-- styles carry meaning needs its key beside it (psw, "Key every style a
-- figure uses"; csci201#252).
-- `alt` is optional: what a screen reader says for a diagram (qwt#259).
-- It goes in `data-fig-alt`, which Quarto's mermaid-init.js makes the
-- accessible name of the drawn SVG; without it the SVG has no name.
-- A file with neither map but a `pages` map (its older form, one diagram
-- holding both sides) puts that diagram under the title.
--
-- A site turns the filter on in its metadata:
--
--   topic-neighborhoods:
--     url: "https://morrison-lab.github.io/csci201/topic-neighborhoods.json"
--     max-age: 3600   # seconds a fetched copy is reused (optional)
--
-- The page's own URL is the site's `website: site-url` plus the page's path,
-- with .qmd replaced by .html; a page the file does not name is left alone.
-- HTML only: slides and PDF handouts are unchanged.
-- The file is cached in `.quarto/topic-neighborhoods/`, so a render fetches it
-- once, not once per page; with no network a cached copy of any age is used,
-- and with none cached the page is left alone and a warning says so.
--
-- Quarto draws a ```{mermaid} cell before any filter runs, so this filter
-- writes the same HTML Quarto writes for one (`<pre class="mermaid mermaid-js">`)
-- and adds Quarto's own Mermaid scripts as a dependency.

local MAX_AGE = 3600
local warned = {}

local function warn(message)
  if warned[message] then return end
  warned[message] = true
  quarto.log.warning("topic-neighborhoods: " .. message)
end

local function read_file(file)
  local f = io.open(file, "r")
  if not f then return nil end
  local text = f:read("a")
  f:close()
  return text
end

local function write_file(file, text)
  local f = io.open(file, "w")
  if not f then return end
  f:write(text)
  f:close()
end

-- The published JSON, decoded, or nil when it cannot be had.
-- The cache is named by a hash of the URL, so a changed or second URL never
-- reads another URL's copy. Its stamp records the last fetch attempt, failed
-- or not, so within `max_age` of a failure the site's other pages skip the
-- fetch instead of each waiting on it again.
local function neighborhoods(url, max_age)
  local root = quarto.project.directory
  local cache_dir = root and pandoc.path.join({ root, ".quarto", "topic-neighborhoods" })
  local key = pandoc.utils.sha1(url)
  local cache = cache_dir and pandoc.path.join({ cache_dir, key .. ".json" })
  local stamp_file = cache_dir and pandoc.path.join({ cache_dir, key .. ".time" })
  local text = cache and read_file(cache)
  local stamp = stamp_file and tonumber(read_file(stamp_file) or "")
  local age = stamp and (os.time() - stamp) or math.huge
  if age > max_age then
    local ok, _, body = pcall(pandoc.mediabag.fetch, url)
    if cache_dir then
      pandoc.system.make_directory(cache_dir, true)
      write_file(stamp_file, tostring(os.time()))
    end
    if ok then
      text = body
      if cache then write_file(cache, text) end
    elseif text then
      warn("could not fetch " .. url .. "; using the copy cached " .. age .. " s ago")
    end
  end
  if not text then
    warn("could not fetch " .. url .. ", and no copy is cached; no diagram added")
    return nil
  end
  local ok, data = pcall(quarto.json.decode, text)
  local function is_map(m) return type(m) == "table" end
  if not ok or type(data) ~= "table"
      or not (is_map(data.pages) or is_map(data.before) or is_map(data.after)) then
    warn(url .. " is not a topic-neighborhoods file; no diagram added")
    return nil
  end
  return data
end

-- The site's `website: site-url`. Quarto does not pass the `website` key to
-- filters, so read it from the project's config files: _quarto.yml and the
-- _quarto-<profile>.yml of each active profile.
local function site_url(root)
  local files = { "_quarto.yml" }
  for _, profile in ipairs(quarto.project.profile or {}) do
    table.insert(files, 1, "_quarto-" .. profile .. ".yml")
  end
  for _, name in ipairs(files) do
    local text = "\n" .. (read_file(pandoc.path.join({ root, name })) or "") .. "\n"
    -- The top-level `website:` block runs to the next unindented line.
    local block = text:match("\nwebsite:[^\n]*\n(.-)\n[^%s#]") or text:match("\nwebsite:[^\n]*\n(.*)")
    -- Its keys share the indentation of its first key line, whatever it is.
    local indent = block and ("\n" .. block):match("\n([ \t]+)[^%s#]")
    local url = indent and ("\n" .. block):match("\n" .. indent .. "site%-url:%s*[\"']?([^%s\"']+)")
    if url then return url end
  end
  return nil
end

-- This page's published URL, from the site's URL and the page's path.
local function page_url()
  local root = quarto.project.directory
  local input = quarto.doc.input_file
  if not root or not input then return nil end
  local site = site_url(root)
  if not site then
    warn("no `site-url` found in the project's config; no diagram added")
    return nil
  end
  local rel = pandoc.path.make_relative(input, root):gsub("\\", "/"):gsub("%.qmd$", ".html")
  return site:gsub("/?$", "/") .. rel
end

local function escape(text)
  return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function add_mermaid()
  local share = os.getenv("QUARTO_SHARE_PATH")
  if not share then
    warn("QUARTO_SHARE_PATH is unset, so Mermaid cannot be added; no diagram added")
    return false
  end
  local dir = pandoc.path.join({ share, "formats", "html", "mermaid" })
  quarto.doc.add_html_dependency({
    name = "quarto-diagram",
    scripts = {
      pandoc.path.join({ dir, "mermaid.min.js" }),
      { path = pandoc.path.join({ dir, "mermaid-init.js" }), afterBody = true },
    },
    stylesheets = { pandoc.path.join({ dir, "mermaid.css" }) },
  })
  return true
end

-- A box holding an introductory sentence, the diagram's key (what its
-- arrow styles and box colors mean, when the JSON gives one; the sentence
-- already says the page's topics are in bold), and the diagram, with its
-- text alternative when the JSON gives one.
local function box(sentence, diagram, map, key, alt)
  local intro = pandoc.Para({ pandoc.Str(sentence) })
  if type(key) == "string" and key ~= "" then
    intro.content:extend({ pandoc.Space(), pandoc.Str(key) })
  end
  if map then
    intro.content:extend({
      pandoc.Space(), pandoc.Str("See the"), pandoc.Space(),
      pandoc.Link({ pandoc.Str("full topic map") }, map), pandoc.Str("."),
    })
  end
  local named = type(alt) == "string" and alt ~= ""
  local figure = pandoc.RawBlock("html",
    '<pre class="mermaid mermaid-js"'
      .. (named and ' data-fig-alt="' .. escape(alt) .. '"' or "")
      .. ">" .. escape(diagram) .. "</pre>")
  return pandoc.Div({ intro, figure }, pandoc.Attr("", { "topic-neighborhood" }))
end

-- Where the end-of-page diagram goes: before the page's bibliography
-- (a top-level `::: {#refs}` Div and the heading just above it), so it
-- stays with the page's own content; otherwise after the last block.
local function end_position(blocks)
  for i, block in ipairs(blocks) do
    if block.t == "Div" and block.identifier == "refs" then
      if i > 1 and blocks[i - 1].t == "Header" then return i - 1 end
      return i
    end
  end
  return #blocks + 1
end

function Pandoc(doc)
  if not quarto.doc.is_format("html") or quarto.doc.is_format("revealjs") then return nil end
  local meta = doc.meta["topic-neighborhoods"]
  if type(meta) ~= "table" or not meta.url then return nil end
  local url = pandoc.utils.stringify(meta.url)
  local max_age = tonumber(meta["max-age"] and pandoc.utils.stringify(meta["max-age"]) or "") or MAX_AGE
  local here = page_url()
  if not here then return nil end
  local data = neighborhoods(url, max_age)
  if not data then return nil end
  local course = data.title or "the course"
  local split = data.before or data.after
  local before, after
  if split then
    before = data.before and data.before[here]
    after = data.after and data.after[here]
  else
    before = data.pages and data.pages[here]
  end
  if not (before or after) or not add_mermaid() then return nil end
  -- `key` and `alt` map each side to page URLs, like `before` and `after`;
  -- an older JSON has neither, and its boxes keep only their sentence.
  local function text_for(field, side)
    local sides = type(data[field]) == "table" and data[field] or {}
    return type(sides[side]) == "table" and sides[side][here] or nil
  end
  if before then
    local sentence = split
      and ("What this page builds on in " .. course
        .. ": arrows lead from earlier topics to this page's topics, in bold.")
      or ("How this page connects to the rest of " .. course
        .. ": its topics are in bold, with the topics just before and after them.")
    doc.blocks:insert(1, box(
      sentence, before, data.map,
      text_for("key", "before"), text_for("alt", "before")))
  end
  if after then
    local sentence = "What builds on this page in " .. course
      .. ": arrows lead from this page's topics, in bold, to later topics."
    doc.blocks:insert(end_position(doc.blocks),
      box(
        sentence, after, data.map,
        text_for("key", "after"), text_for("alt", "after")))
  end
  return doc
end
