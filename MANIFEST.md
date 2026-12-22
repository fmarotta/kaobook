# kaobook distribution manifest

Paths are relative to the `kaobook/` directory in the CTAN archive.
In the development repository the TeX sources are under `source/`
and the distribution README is called `CTAN.md`.

## Classes, packages and technical documentation

Copyright © 2025–2026 Federico Marotta. This work may be distributed
and/or modified under the [LaTeX Project Public License](https://www.latex-project.org/lppl/),
version 1.3 or any later version. It has LPPL maintenance status
`maintained`. The Current Maintainer is Federico Marotta
<federicomarotta@mail.com>. The work consists of the following sources
and their derived files:

| Source | Derived files |
|---|---|
| `kaobook.ins` | DocStrip installer for the sources below |
| `kaobook.dtx` | `kaobook.cls`, `kaohandt.cls`, `kaoreprt.cls`, `kaobook.pdf` |
| `kaobiblio.dtx` | `kaobiblio.sty`, `kaobiblio.pdf` |
| `kaorefs.dtx` | `kaorefs.sty`, `kaorefs.pdf` |
| `kaotheorems.dtx` | `kaotheorems.sty`, `kaotheorems.pdf` |
| `localtoc.dtx` | `localtoc.sty`, `localtoc.pdf` |
| `kaomanual.sty` | Supplied directly |
| `build.lua`, `README.md`, `MANIFEST.md`, `CHANGELOG.md` | None |

The archive includes the PDFs and the licence text (`LICENSE`).
Run `latex kaobook.ins` to generate the runtime files listed above.

## Example book

Federico Marotta dedicates the manual and example sources to the public
domain under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)
to the extent possible under law. The illustrations are credited separately.

- `manual.tex` produces `manual.pdf`.
- In `manual/`: `appendix.tex`, `blinddocument.tex`, `figsntabs.tex`,
  `glossary.tex`, `history.tex`, `intro.tex`, `languages.tex`, `layout.tex`,
  `main.bib`, `mathematics.tex`, `options.tex`, `preface1.tex`, `preface2.tex`,
  `references.tex`, `textnotes.tex`, `v2changes.tex`.

## Illustrations

- `manual/images/monalisa.jpg`: Leonardo da Vinci, *Mona Lisa*, public
  domain. [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Mona_Lisa,_by_Leonardo_da_Vinci,_from_C2RMF_retouched.jpg).
- `manual/images/seaside.jpeg`: seaside photograph by Bushra Feroz,
  [Wikimedia Commons](https://commons.wikimedia.org/w/index.php?curid=68724647),
  [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
