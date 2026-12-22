# kaobook

v2.0.0, 2026/12/22 · Maintained by [Federico Marotta](mailto:federicomarotta@mail.com)

`kaobook` is a LaTeX class for typesetting books with a wide outer margin.
The idea is to put a note, a reference or a small illustration right next
to the passage it belongs to. Should you happen to have a figure which is
too large for the text, you can borrow the margin back.

Here is a short book. In fact, most of it is in the margin.

```latex
\documentclass[english]{kaobook}
\usepackage{babel}

\begin{document}
\mainmatter
\chapter{My Masterpiece}
\sidetoc

\section{The main idea}
I had a very good idea.\sidenote{I forget what it was.}

\section{Conclusions}
I really ought to write these things down.
\end{document}
```

Save it as `main.tex` and, once you have [installed the class](#installation),
run `pdflatex main.tex` or `lualatex main.tex` a few times. The little table
of contents and the notes need several passes to settle into place.
Try leaving out `\mainmatter` and you will see why I put it there:
it is at this point that the class makes room for the notes.

**Already using kaobook?** This branch contains version 2, a rewrite of
the class. Before changing an existing book, make a copy and read the
[migration guide](source/manual/v2changes.tex). You can still find
[version 1 and its examples on `master`](https://github.com/fmarotta/kaobook/tree/master).

## Installation

### On your computer

With a full installation of TeX Live, [download the source](https://github.com/fmarotta/kaobook/archive/refs/heads/ctan.zip)
and unzip it, or clone the `ctan` branch. In the directory containing
`build.lua`, run:

```sh
l3build install
```

This installs the classes and packages in your personal TeX tree. You can
now keep your book wherever you please. If LaTeX seems to have ideas of
its own about which version to use, run `kpsewhich kaobook.cls` from the
directory containing your book. An old copy sitting next to `main.tex`
will take precedence over the one you just installed.
If you installed an earlier development build, check for stale files in
`tex/latex/kao/` in your personal tree. This version uses `tex/latex/kaobook/`.

### For a single project or Overleaf

Run `l3build unpack` on your computer. Copy the following files from
`build/unpacked/` into the directory containing `main.tex`, or upload
them to the root of your Overleaf project:

```text
kaobook.cls    kaohandt.cls    kaoreprt.cls
kaomanual.sty
localtoc.sty   kaobiblio.sty   kaorefs.sty   kaotheorems.sty
```

Choose **pdfLaTeX** or **LuaLaTeX** as the compiler. We test both with
TeX Live 2022 through 2026.

## A somewhat longer book

The [manual](source/manual.tex) is itself a book written with `kaobook`.
If you see something you like, you can look up exactly how it was done:

- [Text and notes](source/manual/textnotes.tex) — sidenotes, unnumbered
  remarks, listings and a little table of contents in the margin.
- [Figures and tables](source/manual/figsntabs.tex) — how to fit the Mona
  Lisa in the margin, give her the whole page, or put her next to her twin.
- [References](source/manual/references.tex) — how to put a citation in
  the margin and still have a bibliography at the end of the book.
- [Page layout](source/manual/layout.tex) — chapter headings, running
  heads, paper sizes and the occasional page without a margin.
- [Mathematics](source/manual/mathematics.tex) — theorems, proofs and boxes.
- [Languages](source/manual/languages.tex) — translating captions and
  cross-references.

To typeset the manual, run **one** of these commands in the repository root:

```sh
l3build doc manual                          # pdfLaTeX
KAO_DOC_ENGINE=lualatex l3build doc manual  # LuaLaTeX
```

Open `build/doc/manual.pdf`. The build enables shell escape for the
code examples, so use a copy of the sources you trust.

To give the short book above the manual's fonts, headings and line spacing,
replace `\usepackage{babel}` with `\usepackage{kaomanual}`. The
[style package](source/kaomanual.sty) loads Babel, pairs a Palatino-style
text face with Linux Biolinum and uses DejaVu Sans Mono for code.
It needs no files from the example book. To borrow the bibliography,
framed theorems or index too, see the preamble of
[manual.tex](source/manual.tex) and the [manual directory](source/manual/).

## What comes with the class?

There are three classes, all based on [KOMA-Script](https://ctan.org/pkg/koma-script):

| For a… | Use | Based on |
|---|---|---|
| Book | `kaobook` | `scrbook` |
| Report | `kaoreprt` | `scrreprt` |
| Handout or article | `kaohandt` | `scrartcl` |

`kaobook` loads `localtoc` for you. The other packages are optional:
load `kaobiblio` for margin citations with `biblatex`, `kaorefs` for
cross-references, and `kaotheorems` for theorem environments, with or
without coloured frames.

## Showcase

Here are some of the books and theses people have typeset with earlier
versions of `kaobook`. If you would like to add yours, please open a
pull request or [send me an email](mailto:federicomarotta@mail.com)!

- [Growing Open Source Projects with a Stable Foundation](https://www.cyrius.com/foss-foundations/growing-open-source-projects.pdf)
- [Cours de physique – Mécanique classique](https://femto-physique.fr/mecanique/pdf/book_meca.pdf)
- [Introduction to Causal Inference](https://www.bradyneal.com/Introduction_to_Causal_Inference-Dec17_2020-Neal.pdf)
- [Formalisation and Meta-Theory of Type Theory](https://github.com/TheoWinterhalter/phd-thesis/releases/latest)
- [Computational Modelling of Terrains](https://github.com/tudelft3d/terrainbook/releases/latest)
- [Meta-analysis of Type Theories with an Application to the Design of Formal Proofs](https://anjapetkovic.com/img/doctoralThesis.pdf)
- [Deep Inference for Graphical Theorem Proving](https://github.com/Champitoad/thesis/releases/tag/v1.0.0)
- [Psychedelic Therapy in Practice](https://www.researchgate.net/publication/389998402)
- [Ayahuasca Revisited](https://www.researchgate.net/publication/389998045)
- [From Underactuation to Quasi-Full Actuation: A Unifying Control Framework for Rigid and Elastic Joint Robots](https://mediatum.ub.tum.de/1662418)

## Help and contributions

If something goes wrong, please [open an issue](https://github.com/fmarotta/kaobook/issues)
and include the shortest document you can devise that reproduces the
problem, along with your compiler and TeX Live version. Suggestions,
corrections to the manual and pull requests are welcome. See the
[contributing guide](CONTRIBUTING.md) for details.

## Acknowledgements

The class owes both its name and its layout to **Ken Arroyo Ohori**, who
kindly allowed me to base it on his doctoral thesis. His post on
[a 1.5-column layout in LaTeX](https://3d.bk.tudelft.nl/ken/en/2016/04/17/a-1.5-column-layout-in-latex.html)
explains the idea beautifully. The [Tufte-LaTeX classes](https://github.com/Tufte-LaTeX/tufte-latex)
were another source of inspiration.

My thanks also go to [Vel](https://www.vel.nz/) for his patience and
invaluable suggestions about the design, and to everyone who has
[contributed on GitHub](https://github.com/fmarotta/kaobook/graphs/contributors)
or sent me an email.

AI assistance was used in developing version 2, including code review,
bug fixes, tests, documentation and release tooling.

## License

The classes and packages are distributed under the
[LaTeX Project Public License](LICENSE). You needn't add a copyright
notice to your book for using `kaobook`. If you would like to acknowledge
it, “This book was typeset with the kaobook class” will do nicely.
The example book is available under CC0 1.0, with separate terms for
the illustrations. See the [manifest](MANIFEST.md) for credits and licences.
