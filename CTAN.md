# kaobook

v2.0.0, 2026/12/22 · Author and maintainer: Federico Marotta
<federicomarotta@mail.com>

LaTeX classes for books (`kaobook`), reports (`kaoreprt`) and handouts
(`kaohandt`) with wide margins, based on KOMA-Script. Start with
`manual.pdf` for examples and the migration guide from version 1.
The five other PDFs document the implementation.

## Installation

With a full TeX Live installation, run `l3build install` in this directory.
Alternatively, run `latex kaobook.ins` and copy the three generated `.cls`
files, four generated `.sty` files and the supplied `kaomanual.sty` into
your project or `tex/latex/kaobook/` in your personal TeX tree.

If upgrading from a development build, remove any old local copies under
`tex/latex/kao/`. Run `kpsewhich kaobook.cls` to check which copy TeX finds.

## A short book

```latex
\documentclass[english]{kaobook}
\usepackage{kaomanual}
\begin{document}
\mainmatter
\chapter{My Masterpiece}
I had a very good idea.\sidenote{I forget what it was.}
\end{document}
```

Run pdfLaTeX or LuaLaTeX several times to position the notes. Both engines
are tested with TeX Live 2022–2026. `kaomanual` loads Babel and supplies
the manual's typography, including Linux Biolinum. For your own fonts,
replace it with `\usepackage{babel}`. For the other examples, see the
preamble of `manual.tex` and the files under `manual/`.

## Rebuilding the documentation

From this directory run `l3build doc` (pdfLaTeX) or
`KAO_DOC_ENGINE=lualatex l3build doc` (LuaLaTeX). Look in `doc/` for the
results. The build uses shell escape for minted, so run it only on trusted
sources. It also uses Biber, MakeIndex, makeglossaries and xindy.
The regression suite is available in the development repository.

## Credits and licences

Inspired by Ken Arroyo Ohori's thesis and Tufte-LaTeX. AI assistance
was used for code review, bug fixes, tests, documentation and release tooling.
The classes, packages and technical documentation use LPPL 1.3 or later.
The example book uses CC0 1.0, except for the illustrations.
See `LICENSE` and `MANIFEST.md` for terms and image credits.

Repository: https://github.com/fmarotta/kaobook

Bug reports: https://github.com/fmarotta/kaobook/issues
