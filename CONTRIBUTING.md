# Contributing to kaobook

Bug reports, feature requests, fixes and improvements to the manual are welcome. See the [issue tracker](https://github.com/fmarotta/kaobook/issues), including issues labelled [help wanted](https://github.com/fmarotta/kaobook/issues?q=is%3Aopen+is%3Aissue+label%3A%22help+wanted%22), and the [code of conduct](https://github.com/fmarotta/kaobook/blob/master/CODE_OF_CONDUCT.md). Fork the repository and base your work on the `ctan` branch. Follow the style of the surrounding code.

## Build and inspect a change

Edit the sources, not the generated files. The class lives in [`source/kaobook.dtx`](source/kaobook.dtx); [`source/kaobook.ins`](source/kaobook.ins) specifies which classes and packages to extract. The manual starts at [`source/manual.tex`](source/manual.tex). It loads [`kaomanual`](source/kaomanual.sty) for its fonts and other settings, so a bare `kaobook` test will look different from the manual.

Run commands from the repository root. If you don't have a local TeX Live distribution, use its docker image:

```sh
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e TEXMFHOME=/tmp/texmf \
  -v "$PWD:/work" -w /work \
  texlive/texlive:latest \
  l3build
```

| Command | What to inspect |
|---|---|
| `l3build check captions` | Runs one test using the current sources. Open `build/test/captions.pdf` in a PDF viewer. |
| `l3build check` | Runs the suite. On a mismatch, inspect `build/test/*.diff` and the corresponding log. |
| `l3build unpack` | Extracts `.cls` and `.sty` files under `build/unpacked/`. |
| `l3build doc` | Builds the manual and package documentation with pdfLaTeX. Open `build/doc/manual.pdf`. |
| `KAO_DOC_ENGINE=lualatex l3build doc` | Builds the same documents with LuaLaTeX, replacing the PDFs from the previous build. |
| `l3build install` | Installs into the current TeX environment's local tree. This is optional; the tests do not need an installed copy. |

### Preparing a CTAN release

Review the changes under `Unreleased` in `CHANGELOG.md`. From a clean
checkout, set the intended version and date, e.g.
`l3build tag --date 2027/01/15 v2.0.1`. Review the diff before committing.
This updates the sources, both READMEs and the changelog. Keep `MANIFEST.md`
and the archive checks in sync when changing the file list.

Run `l3build ctan` on the CI version of TeX Live, then
`python3 .github/check-ctan.py`. The second command extracts the ZIP and
builds the examples and documentation with shell escape enabled for the
documentation. Only run it on a trusted archive. `CTAN.md` becomes
`README.md` in the archive. The CTAN workflow saves `kaobook-ctan.zip`
as an artifact. Submission is manual.

Before submitting, review the code, documentation and redistribution
rights, including third-party material, and test the package yourself.
See the [TeX Live policy on AI assistance](https://tug.org/texlive/aipolicy.html).

On pushes and pull requests to `ctan`, CI tests installation and builds
the documentation with both engines on TeX Live 2022–2026. Each combination
uploads its own PDFs. The pdfTeX regression suite runs on
`ghcr.io/xu-cheng/texlive-debian:latest` and runs again on the first of
each month. GitHub only schedules workflows present on the default branch;
the scheduled job checks out `ctan`. If a PDF comparison changes, check
the TeX Live version in the job log before updating the expected output.

The `minted` fixture runs the highlighter. The regression image includes
`latexminted` and Pygments and uses TeX Live's restricted shell escape.
For a standalone check on TeX Live 2022 or 2023, minted 2 needs
`pygmentize` and `pdflatex -shell-escape`.

## Write a regression test

Extend the closest test in [`testfiles/`](testfiles/) if it already covers the topic. Use a `.pvt` with a `.tpf` expectation for page appearance or PDF links; use a `.lvt` with a `.tlg` expectation when the result is best expressed in the log. Start a visual test with `\input{regression-test.tex}` followed by `\documentclass{kaobook}`. Load only what the example needs.

**Write the inspection instructions in the document body.** Someone opening the PDF should know what to look at, where it belongs, and how to tell if it is wrong—without reading the TeX source. Put the instructions beside the example. For instance:

```latex
\input{regression-test.tex}
\documentclass{kaobook}
\begin{document}
The first footnote on each page should use an asterisk. Click the second
page's asterisk: it should lead to the note on page two. Click the marker
beside that note to return to the same sentence.

First callout\footnote{First page.}
\clearpage
Second callout\footnote{Second page.}
\end{document}
```

- **Make competing outcomes distinguishable.** Use unequal image heights and a wrapping caption to distinguish baseline alignment from top-edge alignment, as in [`panelalignment.pvt`](testfiles/panelalignment.pvt). For geometry, use `showframe` and put odd and even pages side by side, as in [`pagelayout.pvt`](testfiles/pagelayout.pvt).
- **Test the transition as well as the setting.** After a local caption override, show an ordinary float. After a counter reset, repeat the visible number and check that its link still goes to the right place. Use `\clearpage` when a page boundary is part of the test.
- **Keep the output repeatable.** The configuration uses two pdfTeX passes so references can resolve. Pin dates or use fixed sample text instead of `\today` or random content. Fonts and TeX Live versions affect PDF comparisons; investigate an environment change before updating expectations.
- **Review before accepting a baseline.** For an existing test, run `l3build check NAME` first. For a new test, `l3build save NAME` creates the initial expectation and the viewable PDF. Open `build/test/NAME.pdf`, try its links, and check `build/test/NAME.log` for TeX errors and duplicate destinations. A matching snapshot can reproduce a bug. If a known limitation is being recorded, identify it in the document.
- **Commit the fixture and its expectation together.** Once the rendering is intentional, save just the affected baseline with `l3build save NAME`, rerun `l3build check NAME`, then run the suite. Commit `testfiles/NAME.pvt` and `testfiles/NAME.tpf` (or `.lvt` and `.tlg`); leave `build/` out of the commit.

Further reading on l3build:
- https://www.latex-project.org/publications/2022-JAW-TUB-tb133wright-l3build.pdf
- https://github.com/pablgonz/demopkg-jw

## `.dtx` file quick reference

The same `.dtx` serves two purposes. During `unpack`, DocStrip follows the guards selected by the `.ins` file to extract the implementation. During `doc`, LaTeX runs the driver, whose `\DocInput{kaobook.dtx}` typesets the documented source. Commented `\iffalse`–`\fi` blocks hide material from the typeset documentation without suppressing its extraction.

Traditionally, the .dtx file is supposed to be divided in two parts.
The initial part describes the usage of a package's macros for users.
The second part goes between the `\MaybeStop` (a.k.a. `\StopEventually`) and the `\Finale`, and it should contain the implementation.
The reason for this separation is that most users will not be interested in the implementation, so the code would be a big distraction when they just want to know how to use the package.
The code can even be turned off with the `\OnlyDescription` directive in the driver part of the .dtx file.

Write content for humans:
```latex
% \section{Introduction}
% A long time ago, in a galaxy far, \textit{far} away...
%
```

Also for humans, index a paragraph describing `\examplemacro`:
```latex
%\DescribeMacro{\examplemacro}
% Here is how you can use the macro \cs{examplemacro}, which
% has one mandatory argument \marg{arg1}.
% ...
%
```

Send output to all generated files:
```latex
% \iffalse
\newcommand\sayhi{Hi!}
% \fi
```

Send output to a specific file:
```latex
% \iffalse
%<*mypkg>
\newcommand\sayhi{Hi!}
%</mypkg>
% \fi
```

Send output to all generated files AND write it in the documentation:
```latex
% \begin{macro}{\incrementexample}
% Describe the macro in plain text, using vertical bars for verbatim
%    \begin{macrocode}
\newcommand\incrementexample{%
%    \end{macrocode}
% This macro just increments the counter "example"
%    \begin{macrocode}
  \addtocounter{example}{1}%
}
%    \end{macrocode}
% \end{macro}
```

Send output to a specific file AND write it in the documentation:
```latex
% \iffalse
%<*mypkg>
% \fi
% \begin{macro}{\incrementexample}
% <...>
% \end{macro}
% \iffalse
%</mypkg>
% \fi
```

Record changes exactly where they happen:
```latex
% \changes{v1.0}{2002/03/25}{Initial version}
```

Further reading on .dtx files:
- https://mirrors.mit.edu/CTAN/info/dtxtut/dtxtut.pdf
- https://www.texdev.net/2009/10/05/the-dtx-format/
- https://www.texdev.net/2009/10/06/a-model-dtx-file/
