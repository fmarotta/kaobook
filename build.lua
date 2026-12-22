module = "kaobook"

-- directory for typeset documents
docfiledir = "./doc"
-- l3build copies the finished PDFs here, also on a fresh checkout.
function docinit_hook()
  return mkdir(docfiledir)
end
-- directory with source files
-- CTAN places the sources beside build.lua.
sourcefiledir = fileexists("kaobook.ins") and "." or "./source"
ctanreadme = "CTAN.md"
textfiles = {ctanreadme, "LICENSE", "MANIFEST.md", "CHANGELOG.md", "build.lua"}
excludefiles = {"*~", "config-*.lua"}
binaryfiles = {"*.pdf", "*.jpg", "*.jpeg", "*.zip"}
-- source files that should be either unpacked or typeset
sourcefiles = {"*.dtx", "*.ins", "manual.tex", "kaomanual.sty", "manual"}
-- kaomanual is distributed directly; DocStrip generates the other seven.
installfiles = {
  "kaobook.cls", "kaohandt.cls", "kaoreprt.cls", "kaomanual.sty",
  "localtoc.sty", "kaobiblio.sty", "kaorefs.sty", "kaotheorems.sty"
}
-- files that should be typeset as pdf
typesetfiles = {"*.dtx", "*.tex"}
typesetopts = "-shell-escape -halt-on-error -interaction=nonstopmode"
typesetexe = os.getenv("KAO_DOC_ENGINE") or "pdflatex"
assert(typesetexe == "pdflatex" or typesetexe == "lualatex",
  "KAO_DOC_ENGINE must be pdflatex or lualatex")
-- number of runs for typesetting (we need 3 to get the labels and notecolumns right)
typesetruns = 3

-- The book uses glossaries (xindy) and nomencl, unlike the .dtx files.
-- imakeidx runs makeindex for the alphabetical index itself.
specialtypesetting = {
  ["manual.tex"] = {func = function(file, dir, cmd)
    local status = tex(file, dir, cmd)
    for pass = 2, typesetruns + 1 do
      if status ~= 0 then return status end
      -- Side citations only appear in the .bcf once the notes are read back.
      status = biber("manual", dir) + run(dir, "makeglossaries manual") +
        makeindex("manual", dir, ".nlo", ".nls", ".nlg", "nomencl.ist")
      if status ~= 0 then return status end
      status = tex(file, dir, cmd)
    end
    return status
  end}
}

-- files whose version must be incremented
tagfiles = {"*.dtx", "kaomanual.sty", "manual.tex", "README.md", "CTAN.md", "CHANGELOG.md"}
-- function to do the actual increment
function update_tag(file, content, tagname, tagdate)
  -- Normalize and validate inputs
  local version = tagname:match("^v") and tagname or ("v" .. tagname)

  -- Ensure version format: v1.2.3
  if not version:match("^v%d+%.%d+%.%d+$") then
    error("Invalid version format: " .. version .. " (expected v1.2.3)")
  end

  -- Ensure date format: YYYY/MM/DD
  if not tagdate:match("^%d%d%d%d/%d%d/%d%d$") then
    error("Invalid date format: " .. tagdate .. " (expected YYYY/MM/DD)")
  end

  if file:match("%.dtx$") or file:match("%.sty$") then
    -- Example match: [2026/12/22 v2.0.0 kaobook]
    content = content:gsub(
      "%[%d%d%d%d%/%d%d%/%d%d%s+v[%d%.]+%s+kaobook%]",
      string.format("[%s %s kaobook]", tagdate, version)
    )

  elseif file:match("CHANGELOG%.md$") then
    local heading = "## " .. version .. ", " .. tagdate
    local latest = content:match("## (v[%d%.]+), ")
    if latest == version then
      content = content:gsub("## v[%d%.]+, [%d/]+", heading, 1)
    elseif content:find("## " .. version .. ", ", 1, true) then
      error("Version already released: " .. version)
    else
      content = content:gsub("## Unreleased", "## Unreleased\n\n" .. heading, 1)
    end
  else
    content = content:gsub("v[%d%.]+, %d%d%d%d/%d%d/%d%d", version .. ", " .. tagdate, 1)
  end

  return content
end

-- Command to create a custom format for the documentation
local function make_format()
  print("Generating kaomanual.fmt...")
  local temp_dir = os.getenv("TMPDIR") or os.getenv("TEMP") or os.getenv("TMP") or "/tmp"
  target_list["unpack"].func()
  local error_level = run(
    unpackdir,
    "pdflatex -ini -jobname=\"kaomanual\" -output-directory " .. temp_dir .. " \"&pdflatex\" mylatexformat.ltx manual.tex"
  )
  return error_level
end

-- Command to compile the documentation using the custom format
-- SADLY, \sidetoc will not work when using the custom fmt
local function make_draft()
  print("Generating kaomanual.fmt...")
  local temp_dir = os.getenv("TMPDIR") or os.getenv("TEMP") or os.getenv("TMP") or "/tmp"
  target_list["unpack"].func()
  local error_level = run(
    unpackdir,
    "pdflatex " .. typesetopts .. " -output-directory " .. temp_dir .. " -fmt " .. temp_dir .. "/kaomanual.fmt manual.tex"
  )
  return error_level
end

-- Here we add custom targets so we can run `l3build format` and `l3build draft`
target_list["format"] = {
  func = make_format,
  desc = "Generates the kaomanual.fmt file using pdflatex"
}
target_list["draft"] = {
  func = make_draft,
  desc = "Generates the manual.pdf file from the precompiled format"
}

-- number of runs for checking
checkruns = 2
-- only check with pdftex (the PDF-based comparisons are engine specific)
-- (they are also font-specific so we cannot use system fonts with luatex)
checkengines = {"pdftex"}

-- Generate the lists and bibliography between passes without shell escape.
function runtest_tasks(name, run)
  if name == "bibliography" and run == 1 then
    return "biber bibliography"
  end
  if name == "backlists" and run == 1 then
    return "makeindex backlists.idx && makeindex backlists.nlo -s nomencl.ist -o backlists.nls"
  end
  return ""
end
