# kaobook

For build instructions and code conventions, see [Contributing to kaobook](CONTRIBUTING.md).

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
  * [x] make them work for even pages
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
* [ ] sidecaption
  * [x] `\captionabove`, `\captionbelow`, and `\captionbeside` override the kao default
  * [ ] assess caption and subcaption packages compatibility
* [x] boxes
* [ ] theorem environments
  * [ ] Add exercise
* [x] pdf bookmarks
* [x] kaorefs
* [ ] special environments
  * [x] subcaption
    * kaominipages less than fullwidth are ugly, one needs to manually center them (e.g. `\hspace*{.25\linewidth}\begin{kaominipage}[b]{.5\linewidth}`)... however it's easy enough to wrap the kaominipage in a latexminipage and use `\centering`
    * see testfiles for recipies about top/bottom/mixed alignment
  * [x] wrapfig
  * [x] longtable
  * [x] rotating
  * [x] minted
    * wrap the minted environment in a vbox to align the caption to bottom, otherwise it's stuck at the baseline of the first line. caption above (the default in kaobook) works seamlessly.
  * [x] lstlisting
  * [x] condinuedfloat (this is from subfig or subcaption package, we should consider reimplementing it)
* [x] `kaohandt` — handouts based on `scrartcl`
* [x] `kaoreprt` — lightweight reports based on `scrreprt`
* [x] non-english languages
* [ ] CI improvements
  * [ ] run regression tests for texlive latest
  * [ ] check package installation and manual compilation in the past 5 texlives
  * [ ] build with pdflatex AND lualatex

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
