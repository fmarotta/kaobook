# kaobook

## For Developers

The code for the classes and packages of the kao bundle is found in the `source` directory, organized as .dtx and .ins files.
These need to be unpacked into .cls and .sty files before they can be used.
The `source` directory also contain the .tex file which typesets the manual.
Test files and corresponding expectations are in the `testfiles` directory.
Here is a typical development workflow.

1. Make your own fork of the repository and clone it, e.g. `git clone git@github.com/fmarotta/kaobook`
1. Edit one of the .dtx or other files in `./source` to add a feature or fix a bug
1. Compile the .dtx into local .cls and .sty files: `l3build unpack`, they will be saved under `build/unpacked`
1. Generate the documentation and the manual: `l3build doc`, they will be saved in `docs`
1. Create a new test file, e.g. `testfiles/mytest.pvt` (for PDF comparison) or `testfiles/mytest.lvt` (for log comparison)
1. Save the expectation for that test: `l3build save mytest`, this creates the raw PDF at `build/test/mytest.pdf` and the expectation file at `testfiles/mytest.tpf` (for PDF comparison) or `testfiles/mytest.tlg` (for log comparison)
1. Run the tests: `l3build check`, this will compare the new .tpf or .tlg with the saved ones and raise errors if they differ
1. Install the .cls and .sty files in your local texmf directory: `l3build install`
1. Verify that everything works, then bump the package version: `l3build tag --date <YYYY/MM/DD> --version <MAJOR.MINOR.PATCH>`
1. Prepare release for CTAN: TODO

Further reading on l3build:
- https://www.latex-project.org/publications/2022-JAW-TUB-tb133wright-l3build.pdf
- https://github.com/pablgonz/demopkg-jw

### .dtx file quick reference

`DocStrip` reads the .dtx file twice.
The first time it only looks at the uncommented `<driver>` code.
This creates a "template" for the .tex file with the documentation, which has the line `\DocInput{kao.dtx}` at its core.
The second time it looks at the commented code and generates the documentation.
Blocks between `\iffalse`-`\fi` are read by docstrip and may be sent to output files, but they are not included in the documentation.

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
%<mypkg>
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

## Roadmap

The goal is to reach feature parity with the old kaobook version, then try to upload the package to CTAN.

* [x] page layout with typearea
  * [x] widepar
  * [x] widefigure
  * [x] widetable
* [x] chapterformat
  * [x] kao signature
  * [x] image
  * [x] lines
  * [x] plain
  * [ ] make them work for even pages
* [x] header and footer
* [x] listing style
* [x] kaobiblio
* [x] localtoc
* [x] margin stuff
  * [x] sidepar
  * [x] sidenote
  * [x] sidetoc
  * [x] sidefigure
  * [x] sidetable
  * [x] sidelisting
  * [x] sidepage
  * [x] sidecite
* [x] sidecaption
  * [x] `captionbeside` uses KOMA-Script's own caption placement
* [x] boxes
* [x] theorem environments
* [x] pdf bookmarks
* [x] kaorefs
* [ ] special environments
  * [x] subcaption
    * kaominipages less than fullwidth are ugly, one needs to manually center them (e.g. `\hspace*{.25\linewidth}\begin{kaominipage}[b]{.5\linewidth}`)... however it's easy enough to wrap the kaominipage in a latexminipage and use `\centering`
    * alignment "t" aligns everything (includnig the sidecaption) to the baseline of the graphics, alignment "b" aligns everything to the bottom of the captions. to align everything to the very top, is an unsolved problem.
  * [x] wrapfig
  * [x] longtable
  * [x] rotating
  * [x] minted
    * wrap the minted environment in a vbox to align the caption to bottom, otherwise it's stuck at the baseline of the first line. caption above (the default in kaobook) works seamlessly.
  * [x] lstlisting
  * [ ] condinuedfloat (this is from subfig or subcaption package, we should consider reimplementing it)
* [ ] kaohandt
* [ ] kaoreprt
* [ ] non-english languages

### Ideas

* [ ] we have redefined the `\@float` environment to provide our own caption style; in the original kaobook we used the floatrow package. Explore the tradeoffs of the approaches.
  * [ ] the manual should make it clear that you can achieve almost everything that floatrow offers with raw KOMAScript.
  * [ ] because we use a minipage, we can put footnotes inside floats (normally a floatrow feature I guess)
  * [ ] I thought the only thing we lack is the H option, but actually we have figure- and table-!!! I redefined minipage to customize their caption.
  * [ ] Maybe the only missing feature is the float row, where you have many floats in a row.
* [ ] separate package for margin material with the following interface
  * `\sidepar{<text>}` uses notecolumn: it floats and it breaks across pages
  * `\sidepar*{<text>}` uses marginpar: it floats but does not break (consider also the marginfit package)
  * `\sidepar[<offset>]{<text>}` uses marginnote: its position is fixed
* [ ] prevent side citations to break (https://github.com/fmarotta/kaobook/pull/306#issuecomment-3689017924)
* [ ] consider extending the marginpar layer beyond textheight, to emulate marginpar
* [ ] the footmisc documentation discusses the limitations of marginpar, compare with makenote.
* [ ] automatic detection of floating environments (through `\if@minipage`, see ltfloat.dtx in standard LaTeX) and use of the fixed version of `\sidenote`. Old kaobook had this, now I'm not sure we need it since `\makenote` is not floating like `\marginpar`.
* [ ] make space for sidecaptions with notecolumn
  * using makenote for captions is tricky because of floating. the figure may end up just after a very long note, which would push the caption down. is it possible to put a barrier or reserve some space so that the sidecaption has priority over other notes? We can use `\syncwithnotecolumn` before and after the sidecaption's content, but it's a big tradeoff since the figure will shift down.
* [ ] ability to refer to the same citation multiple times (similar to `\footref` in KOMA-Script)
* [ ] check out biblatex-ext to modify bibliography styles
* [ ] special environments, such as ContinuedFloat (see latex wikibook), longtable, and widelisting (from the minted package)
* [ ] kaomarginskip above and below
* [ ] https://tony-zorman.com/posts/phd-typesetting.html
* [ ] debloat: kaobook is fully-featured (algorithms, glossary, index...) while kaoreport is more bare-bones.

### Mindblowns

* Saw in the `placeins` package: set ``\catcode`V`` to 14 so that all lines that start with V are treated as comments; when "verbose" option is active, set the catcode to 9 so the V's are ignored
* When it encounters an if statement, TeX looks ahead without expanding, until it finds a matching `\fi`; the matching must be literal, so using `\csname if<something>\endcsname` in a nested conditional can screw things up.
* (maybe not accurate) In a similar spirit, the .dtx parser may do something similar; using `\newif\if<something>` apparently messes everything up, so people use `\expandafter\newif\csname if<something>\endcsname` or wrap the code in `\begin{macrocode}-\end{macrocode}`.
* tricks to deal with dependency order: re-load the package in the main.tex (e.g. load varioref, hyperref, and cleveref in this order, even if hyperref was already loaded in the class). all packages that should be loaded after hyperref are wrapped in \afteratendofpackage, so they should be reloaded again.
* precompiling the preamble: https://web.archive.org/web/20160912114941/http://www.howtotex.com:80/tips-tricks/faster-latex-part-iv-use-a-precompiled-preamble/
