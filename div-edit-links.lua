-- div-edit-links.lua: give each div that lives in its own subfile a pencil
-- link that opens that subfile in the forge's web editor (qwt#254).
--
-- The page-level "Edit this page" link (repo-actions: [edit]) opens the
-- page's spine, which is mostly include shortcodes. Quarto expands those
-- includes before any filter runs, so the AST says nothing about which file
-- a div came from. This filter recovers it from the layout instead: a
-- subfile (`_*.qmd`) holds one top-level div (gha's check-one-div-per-subfile),
-- so the first `::: {#id ...}` fence of each subfile names the div it holds.
--
-- The filter indexes every subfile of the project once, then writes a map
-- from each id on the page that the index holds to its subfile's path from
-- the project root. List it at `pre-ast` (`- at: pre-ast` and `path:`), since
-- later Quarto has turned theorem-type divs into nodes that hide their ids.
-- A script (div-edit-links.html, beside this file) builds each link from the page's own "Edit this page" link, swapping the page's
-- path for the subfile's, so the links follow `repo-url`, `repo-branch` and
-- `repo-subdir` without reading them here (Quarto does not pass `website`
-- metadata to filters). A site without `repo-actions: [edit]` gets no links.
-- HTML only, not revealjs.
--
-- `div-edit-links: false` in a page's metadata turns the links off there.
-- No link is made for an id that two subfiles define, or for a subfile in
-- a git submodule, whose edit URL would be another repository's.

local skip_dirs = {
  [".git"] = true,
  [".quarto"] = true,
  ["_site"] = true,
  ["_freeze"] = true,
  ["node_modules"] = true,
  ["renv"] = true,
}

local function is_html()
  return quarto.doc.is_format("html") and not quarto.doc.is_format("revealjs")
end

local function project_dir()
  local dir = quarto.project and quarto.project.directory
  if dir and dir ~= "" then
    return dir
  end
  return pandoc.system.get_working_directory()
end

local function read_file(path)
  local handle = io.open(path, "r")
  if not handle then
    return nil
  end
  local text = handle:read("*a")
  handle:close()
  return text
end

-- Paths of the submodules, from .gitmodules, relative to the project root.
local function submodule_paths(root)
  local paths = {}
  local text = read_file(pandoc.path.join({ root, ".gitmodules" }))
  if not text then
    return paths
  end
  for path in text:gmatch("path%s*=%s*([^\r\n]+)") do
    paths[(path:gsub("%s+$", ""):gsub("/+$", ""))] = true
  end
  return paths
end

-- The id of the first div fence in a subfile, or nil.
local function first_div_id(path)
  local handle = io.open(path, "r")
  if not handle then
    return nil
  end
  for line in handle:lines() do
    if line:match("^:::+") then
      handle:close()
      local attrs = line:match("{([^}]*)}")
      return attrs and attrs:match("#([^%s}]+)")
    end
  end
  handle:close()
  return nil
end

local function is_dir(path)
  local ok, entries = pcall(pandoc.system.list_directory, path)
  return ok and entries ~= nil
end

local function walk(root, rel, submodules, index)
  local dir = rel == "" and root or pandoc.path.join({ root, rel })
  local ok, entries = pcall(pandoc.system.list_directory, dir)
  if not ok then
    return
  end
  table.sort(entries)
  for _, name in ipairs(entries) do
    local child = rel == "" and name or (rel .. "/" .. name)
    local full = pandoc.path.join({ root, child })
    if name:match("%.qmd$") then
      if name:sub(1, 1) == "_" then
        local id = first_div_id(full)
        if id then
          if index[id] == nil then
            index[id] = child
          elseif index[id] ~= child then
            index[id] = false
          end
        end
      end
    elseif not skip_dirs[name] and name:sub(1, 1) ~= "."
        and not submodules[child] and is_dir(full) then
      walk(root, child, submodules, index)
    end
  end
end

local index = nil

local function subfile_index()
  if index == nil then
    index = {}
    local root = project_dir()
    walk(root, "", submodule_paths(root), index)
  end
  return index
end

-- The subfile path of each div on this page whose id the index holds.
-- The filter runs at `pre-ast`, before Quarto turns theorem-type divs into
-- custom nodes that hide their ids from a later Div walk.
local function page_files(doc)
  local files = {}
  local found = false
  doc:walk({
    Div = function(div)
      local path = div.identifier ~= "" and subfile_index()[div.identifier]
      if path then
        files[div.identifier] = path
        found = true
      end
    end,
  })
  return found and files or nil
end

-- The page's own path from the project root, as its edit link ends.
local function page_path()
  local input = quarto.doc.input_file
  if not input or input == "" then
    return nil
  end
  local rel = pandoc.path.make_relative(input, project_dir())
  return (rel:gsub("\\", "/"))
end

local function add_script(doc, files)
  local page = page_path()
  if not page then
    return doc
  end
  local script_path = pandoc.path.join({
    pandoc.path.directory(PANDOC_SCRIPT_FILE), "div-edit-links.html"
  })
  local script = read_file(script_path)
  if not script or script == "" then
    return doc
  end
  doc.blocks:insert(pandoc.RawBlock("html",
    '<script type="application/json" id="div-edit-links-page">'
    .. pandoc.json.encode({ page = page, files = files }) .. "</script>"))
  doc.blocks:insert(pandoc.RawBlock("html", script))
  return doc
end

function Pandoc(doc)
  if not is_html() or doc.meta["div-edit-links"] == false then
    return doc
  end
  local files = page_files(doc)
  if not files then
    return doc
  end
  return add_script(doc, files)
end
