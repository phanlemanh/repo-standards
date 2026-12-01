"""The glossary of tools/ledgers.py: ontology/glossary/<Term>.md, one term each, and
ontology/glossary.md drawn from them (vendored by repo-setup).

Split out of ledgers.py to keep each file short. It is entered through ledgers.py (`draw`, `check`,
`add-term`), and every name here stays reachable there (`ledgers.Term`, `ledgers.GLOSSARY_DIR`), so
the other ledger tools and a repository's own code read them where they always did. It imports
ledgers by name; ledgers.py makes that name work when it runs as a script. Only the Python standard
library is used.
"""

from __future__ import annotations

from pathlib import Path

import ledgers as led

GLOSSARY_DIR = "ontology/glossary"
GLOSSARY_HEAD = "ontology/glossary.head.md"
GLOSSARY_FILE = "ontology/glossary.md"
GLOSSARY_SOURCE = f"{GLOSSARY_DIR}/"
GLOSSARY_COLUMNS = ("Term (code name)", "Definition", "Not to be confused with", "Display name")
GLOSSARY_COMMENT = "<!-- Add your terms above"
DEFAULT_GLOSSARY_HEAD = """# Glossary

One line per business term. If two people could understand a word differently,
it belongs here. Code, docs and agents must use these exact names.
"""
ADD_TERM_HOW = 'python3 tools/ledgers.py add-term <Term> --definition "<text>"'


class Term:
    """One glossary fragment as read from disk; `problems` is empty when it is well formed."""

    def __init__(self, path: Path) -> None:
        self.path = path
        self.problems: list[str] = []
        fields, self.definition = led.read_fragment(path)
        self.term = fields.get("term", "")
        self.display = fields.get("display", "")
        self.not_confused_with = fields.get("not_confused_with", "")
        rel = f"{GLOSSARY_DIR}/{path.name}"
        if fields.get("__broken__"):
            self.problems.append(
                f"{rel}: no front matter (lines term:, display:, not_confused_with: between --- "
                "lines)"
            )
            return
        if not self.term:
            self.problems.append(f"{rel}: term is missing")
        elif path.name != f"{self.term}.md":
            self.problems.append(
                f"{rel}: the file name is not the term '{self.term}' ({self.term}.md)"
            )
        if not self.display:
            self.problems.append(f"{rel}: display is missing")
        if not self.definition:
            self.problems.append(
                f"{rel}: the definition (the text after the front matter) is missing"
            )


def glossary_files(root: Path) -> list[Path]:
    folder = root / GLOSSARY_DIR
    if not folder.is_dir():
        return []
    return sorted(p for p in folder.iterdir() if p.is_file() and not p.name.startswith("."))


def escape_cell(text: str) -> str:
    return text.replace("|", "\\|")


def glossary_row(term: Term) -> str:
    cells = (f"`{term.term}`", term.definition, term.not_confused_with, term.display)
    return "| " + " | ".join(escape_cell(c) for c in cells) + " |"


def glossary_body(root: Path) -> str:
    head_path = root / GLOSSARY_HEAD
    head = head_path.read_text(encoding="utf-8") if head_path.is_file() else DEFAULT_GLOSSARY_HEAD
    terms = sorted((t for t in map(Term, glossary_files(root)) if t.term), key=lambda t: t.term)
    table = [
        "| " + " | ".join(GLOSSARY_COLUMNS) + " |",
        "| " + " | ".join("---" for _ in GLOSSARY_COLUMNS) + " |",
    ]
    table += [glossary_row(t) for t in terms]
    return head.rstrip("\n") + "\n\n" + "\n".join(table) + "\n"


def draw_glossary(root: Path, quiet: bool) -> int | None:
    """Draw ontology/glossary.md, even with no term (wiki_lint reads it). None if not fragments."""
    if not (root / "ontology").is_dir() or led.shape_of(root, "glossary") != led.FRAGMENTS:
        return None
    return led.draw_ledger(
        root,
        GLOSSARY_FILE,
        GLOSSARY_SOURCE,
        "glossary",
        glossary_body(root),
        ADD_TERM_HOW,
        quiet,
    )


def check_glossary(root: Path) -> list[str]:
    problems: list[str] = []
    files = glossary_files(root)
    for path in files:
        if path.suffix != ".md":
            problems.append(
                f"{GLOSSARY_DIR}/{path.name}: a term is a .md file named after the term"
            )
        else:
            problems += Term(path).problems
    if files and led.shape_of(root, "glossary") == led.ONE_FILE:
        problems.append(
            f"{GLOSSARY_FILE} is kept by hand and {GLOSSARY_DIR}/ has terms: two sources for the "
            "glossary. "
            + led.two_sources_way(root, "glossary", GLOSSARY_FILE, GLOSSARY_DIR, ADD_TERM_HOW)
        )
    return problems
