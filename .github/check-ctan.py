"""Verify the contents and rebuildability of a trusted local kaobook release."""

import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile


classes = {"kaobook", "kaohandt", "kaoreprt"}
sources = {"kaobook", "kaobiblio", "kaorefs", "kaotheorems", "localtoc"}
runtime = {c + ".cls" for c in classes} | {s + ".sty" for s in sources - {"kaobook"}}
documents = sources | {"manual"}
expected = {
    "README.md", "MANIFEST.md", "LICENSE", "CHANGELOG.md", "build.lua",
    "kaobook.ins", "kaomanual.sty", "manual.tex", "manual/main.bib",
    "manual/images/monalisa.jpg", "manual/images/seaside.jpeg",
}
expected.update(s + ".dtx" for s in sources)
expected.update(s + ".pdf" for s in documents)
expected.update("manual/" + p.name for p in Path("source/manual").glob("*.tex"))


def run(directory, *args):
    subprocess.run(args, cwd=directory, check=True)


with TemporaryDirectory() as tmp:
    root = Path(tmp) / "kaobook"
    with ZipFile("kaobook-ctan.zip") as archive:
        names = {"kaobook/" + name for name in expected}
        actual = set(archive.namelist())
        if names != actual or len(actual) != len(archive.namelist()):
            raise SystemExit(f"Duplicate or unexpected archive contents: {names ^ actual}")
        for item in archive.infolist():
            if item.filename.endswith((".jpg", ".jpeg", ".pdf")) and item.internal_attr & 1:
                raise SystemExit(f"Binary file flagged as text: {item.filename}")
        archive.extractall(tmp)

    readme = (root / "README.md").read_text()
    if readme != Path("CTAN.md").read_text():
        raise SystemExit("Incorrect distribution README")
    for image in (root / "manual/images").iterdir():
        original = Path("source/manual/images") / image.name
        if image.read_bytes() != original.read_bytes():
            raise SystemExit(f"Damaged illustration: {image.name}")

    # Test the manual installation route without access to the example book.
    run(root, "latex", "-halt-on-error", "-interaction=nonstopmode", "kaobook.ins")
    smoke = Path(tmp) / "smoke"
    smoke.mkdir()
    for name in runtime | {"kaomanual.sty"}:
        (smoke / name).write_bytes((root / name).read_bytes())
    example = re.search(r"```latex\n(.*?)```", readme, re.S).group(1)
    for cls in sorted(classes):
        tex = example if cls == "kaobook" else (
            rf"\documentclass{{{cls}}}\begin{{document}}Hello\end{{document}}"
        )
        (smoke / "example.tex").write_text(tex)
        for _ in range(2):
            run(smoke, "pdflatex", "-halt-on-error", "-interaction=nonstopmode", "example.tex")

    # Remove generated files so the documentation must build from source.
    for name in runtime | {s + ".pdf" for s in documents}:
        (root / name).unlink()
    run(root, "l3build", "doc")
    for name in documents:
        log = (root / "build/doc" / (name + ".log")).read_text(errors="replace")
        if "There were undefined references" in log or "There were undefined citations" in log:
            raise SystemExit(f"Unresolved references in {name}")
        if not (root / "doc" / (name + ".pdf")).stat().st_size:
            raise SystemExit(f"Empty PDF: {name}")
    print("Verified archive, three classes and six rebuilt PDFs.")
