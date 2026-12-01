#!/usr/bin/env python3
"""Check that ontology/ and wiki/ are consistent (vendored by repo-setup).

Errors (exit 1): broken structure that misleads people and agents.
Warnings: things to tidy up (use --strict to fail on them too).

  python3 tools/wiki_lint.py [--root DIR] [--strict] [--json]

Checks
  ontology  entity files parse; name matches file; property types valid; enum/ref complete;
            relations point to existing entities; entities appear in the glossary;
            referenced wiki pages and code paths exist.
  wiki      every page has front matter with a known type and a title; pages live in the
            folder of their type; filenames follow the pattern; required sections exist;
            must_link rules hold; relative links resolve; pages are reachable from index.md.
            A link to a missing file that git ignores and does not track is a drawn file not
            drawn yet: a warning, not an error.
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ontology_actions
from repo_ontology import (
    YamlError,
    find_repo_root,
    load_yaml_file,
    parse_yaml,
    split_front_matter,
)

try:  # an older repository may not have the tool: its index is then kept by hand
    import ledgers
except ImportError:
    ledgers = None

PROPERTY_TYPES = {
    "string",
    "text",
    "integer",
    "number",
    "boolean",
    "date",
    "datetime",
    "uuid",
    "enum",
    "ref",
}
CARDINALITIES = {"one-to-one", "one-to-many", "many-to-one", "many-to-many"}
SPECIAL_PAGES = {"index", "log"}
LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
HEADING = re.compile(r"^##\s+(.+?)\s*$", re.MULTILINE)


class Report:
    def __init__(self) -> None:
        self.errors: list[dict[str, str]] = []
        self.warnings: list[dict[str, str]] = []

    def error(self, path: str, msg: str) -> None:
        self.errors.append({"path": path, "message": msg})

    def warn(self, path: str, msg: str) -> None:
        self.warnings.append({"path": path, "message": msg})


def rel(root: Path, p: Path) -> str:
    try:
        return p.resolve().relative_to(root).as_posix()
    except ValueError:
        return p.as_posix()


def filename_regex(spec: str) -> re.Pattern[str]:
    pattern = re.escape(spec)
    pattern = pattern.replace(r"YYYY\-Www", r"\d{4}-W\d{2}")
    pattern = pattern.replace("NNNN", r"\d{4}").replace(r"YYYY\-MM\-DD", r"\d{4}-\d{2}-\d{2}")
    pattern = pattern.replace(r"short\-title", r"[a-z0-9]+(?:-[a-z0-9]+)*")
    return re.compile("^" + pattern + "$")


def check_ontology(root: Path, rep: Report) -> dict[str, dict[str, Any]]:
    entities = check_model(root, rep)
    if not (root / "ontology").is_dir():
        return entities
    glossary = root / "ontology" / "glossary.md"
    gtext = glossary.read_text(encoding="utf-8") if glossary.exists() else ""
    if not glossary.exists():
        rep.error("ontology/glossary.md", "missing glossary")
    for name in entities:
        if not re.search(rf"\b{re.escape(name)}\b", gtext):
            rep.warn("ontology/glossary.md", f"entity '{name}' is not defined in the glossary")
    return entities


def _is_one_of(value: Any, known: Any) -> bool:
    """`value` is one of `known`; a list or a mapping written there is not (nor does it stop the
    check)."""
    return isinstance(value, str) and value in known


def check_model(root: Path, rep: Report) -> dict[str, dict[str, Any]]:
    """The model alone: entities, relations, actions and roles, not the glossary (which `make
    derived` may draw after the code). tools/ontology_codegen.py writes code only when this finds
    no error."""
    entities: dict[str, dict[str, Any]] = {}
    folder = root / "ontology" / "entities"
    if not (root / "ontology").is_dir():
        rep.warn("ontology/", "no ontology/ folder")
        return entities
    files = sorted(f for f in folder.glob("*.y*ml") if not f.name.startswith("_"))
    for f in files:
        path = rel(root, f)
        try:
            data = parse_yaml(f.read_text(encoding="utf-8"))
        except YamlError as exc:
            rep.error(path, f"invalid YAML: {exc}")
            continue
        if not isinstance(data, dict):
            rep.error(path, "entity file must be a mapping")
            continue
        entities[f.stem] = data
        if data.get("name") != f.stem:
            rep.error(path, f"name '{data.get('name')}' must match the file name '{f.stem}'")
        if not data.get("description"):
            rep.warn(path, "missing description")

    for name, data in entities.items():
        path = f"ontology/entities/{name}.yaml"
        props = data.get("properties") or {}
        if not isinstance(props, dict):
            rep.error(path, "properties must be a mapping of name -> {type: ...}")
            props = {}
        for pname, spec in props.items():
            if not isinstance(pname, str):
                rep.error(path, f"property names must be text: quote '{pname}' or rename it")
                continue
            if not isinstance(spec, dict):
                rep.error(path, f"property '{pname}' must be a mapping like {{type: string}}")
                continue
            ptype = spec.get("type")
            if not isinstance(ptype, str) or ptype not in PROPERTY_TYPES:
                rep.error(
                    path,
                    f"property '{pname}': unknown type '{ptype}' "
                    f"(use one of: {', '.join(sorted(PROPERTY_TYPES))})",
                )
            if ptype == "enum" and not (isinstance(spec.get("values"), list) and spec["values"]):
                rep.error(path, f"property '{pname}': enum needs values: [...]")
            if ptype == "ref" and not _is_one_of(spec.get("target"), entities):
                rep.error(path, f"property '{pname}': ref target '{spec.get('target')}' not found")
        subtypes = data.get("subtypes") or {}
        if not isinstance(subtypes, dict):
            rep.error(path, "subtypes must be a mapping of name -> {description: ..., rule: ...}")
            subtypes = {}
        for sub, sspec in subtypes.items():
            if not isinstance(sspec, dict) or not sspec.get("description"):
                rep.warn(path, f"subtype '{sub}' should have a description")
        rules = data.get("rules") or []
        if not isinstance(rules, list):
            rep.error(path, "rules must be a list of {id: ..., description: ...}")
            rules = []
        for rule in rules:
            if isinstance(rule, dict):
                target = rule.get("implemented_in")
                if target and not (root / str(target)).exists():
                    rep.warn(path, f"rule '{rule.get('id')}': implemented_in '{target}' not found")
        wiki = data.get("wiki")
        if wiki and not (root / str(wiki)).exists():
            rep.warn(path, f"wiki page '{wiki}' does not exist yet")

    try:
        relations = load_yaml_file(root / "ontology" / "relations.yaml") or {}
    except YamlError:  # ontology_checks.py says so
        relations = {}
    listed = relations.get("relations") if isinstance(relations, dict) else None
    for r in listed if isinstance(listed, list) else []:  # another shape: ontology_checks.py
        if not isinstance(r, dict):
            rep.error("ontology/relations.yaml", "each relation must be a mapping")
            continue
        label = f"{r.get('from')} -{r.get('name')}-> {r.get('to')}"
        for end in ("from", "to"):
            if not _is_one_of(r.get(end), entities):
                rep.error("ontology/relations.yaml", f"{label}: '{r.get(end)}' is not an entity")
        if r.get("cardinality") and not _is_one_of(r.get("cardinality"), CARDINALITIES):
            rep.error(
                "ontology/relations.yaml", f"{label}: unknown cardinality '{r.get('cardinality')}'"
            )

    ontology_actions.lint(root, entities, rep.error, rep.warn)
    return entities


NOT_DRAWN = "is not drawn yet (git ignores it): run `make derived`, or the tool that draws it"


def not_drawn(root: Path, dest: Path) -> bool:
    """A missing file that git ignores and does not track: a file another step draws
    (design-assembly's design/screens.yaml), not drawn on this clone yet. Not a broken link.
    Outside a git work tree, or without git, nothing is known, so the link stays broken."""
    try:
        path = dest.resolve().relative_to(root).as_posix()
        proc = subprocess.run(  # noqa: S603
            ["git", "-C", str(root), "check-ignore", "-q", "--", path],  # noqa: S607
            capture_output=True,
            check=False,
        )
    except (ValueError, OSError):
        return False
    return proc.returncode == 0


def is_fragment_file(wiki: Path, page: Path) -> bool:
    """A file of the wiki that is no page: a head file, an entry of wiki/log/, a hidden file."""
    parts = page.relative_to(wiki).parts
    return (
        page.name.endswith(".head.md")
        or parts[0] == "log"
        or any(part.startswith(".") for part in parts)
    )


def check_wiki(root: Path, rep: Report, entities: dict[str, dict[str, Any]]) -> None:
    wiki = root / "wiki"
    if not wiki.is_dir():
        rep.warn("wiki/", "no wiki/ folder")
        return
    page_types = load_yaml_file(root / "ontology" / "page-types.yaml") or {}
    if not isinstance(page_types, dict) or not page_types:
        rep.error("ontology/page-types.yaml", "missing or empty: wiki pages cannot be checked")
        page_types = {}

    pages = [page for page in sorted(wiki.rglob("*.md")) if not is_fragment_file(wiki, page)]
    index = wiki / "index.md"
    drawn_index = ledgers is not None and ledgers.shape_of(root, "index") == ledgers.FRAGMENTS
    if not index.exists():
        rep.error("wiki/index.md", "missing: agents start here")
    linked_from_index: set[Path] = set()
    reachable: set[Path] = set()

    def scan_links(page: Path, body: str) -> None:
        visible = re.sub(r"<!--.*?-->|```.*?```|`[^`\n]*`", "", body, flags=re.DOTALL)
        for target in LINK.findall(visible):
            if re.match(r"^[a-z]+:", target) or target.startswith("#"):
                continue
            dest = (page.parent / target.split("#", 1)[0]).resolve()
            if not dest.exists() and not_drawn(root, dest):
                rep.warn(rel(root, page), f"link '{target}' {NOT_DRAWN}")
            elif not dest.exists():
                rep.error(rel(root, page), f"broken link '{target}'")
            elif dest.suffix == ".md":
                reachable.add(dest)
                if page == index:
                    linked_from_index.add(dest)

    for page in pages:
        path = rel(root, page)
        text = page.read_text(encoding="utf-8")
        if ledgers is not None and page.name in ("index.md", "log.md") and page.parent == wiki:
            drawn_text, _ = ledgers.read_stamped(page)
            if drawn_text is not None:  # a drawn file is not a page: only its links count
                scan_links(page, drawn_text)
                continue
        try:
            fm, body = split_front_matter(text)
        except YamlError as exc:
            rep.error(path, f"invalid front matter: {exc}")
            continue
        if fm is None:
            rep.error(path, "missing front matter (--- type: ... title: ... ---)")
            fm, body = {}, text
        ptype = fm.get("type")
        if not ptype or not fm.get("title"):
            rep.error(path, "page has no type or title")
            scan_links(page, body)
            continue
        if ptype in SPECIAL_PAGES:
            pass
        elif ptype not in page_types:
            known = ", ".join(sorted(page_types)) or "none defined"
            rep.error(path, f"unknown page type '{ptype}' (known: {known})")
        else:
            spec = page_types[ptype] or {}
            folder = spec.get("folder")
            if folder and rel(root, page.parent) != str(folder).rstrip("/"):
                rep.error(path, f"type '{ptype}' pages belong in {folder}/")
            if spec.get("filename") and not filename_regex(str(spec["filename"])).match(page.name):
                rep.error(path, f"file name should look like {spec['filename']}")
            for field in spec.get("fields") or []:
                if fm.get(field) in (None, ""):
                    rep.error(path, f"front matter needs '{field}'")
            allowed = spec.get("statuses")
            if allowed and fm.get("status") not in allowed:
                rep.error(path, f"status '{fm.get('status')}' is not one of: {', '.join(allowed)}")
            headings = {h.strip().lower() for h in HEADING.findall(body)}
            for section in spec.get("sections") or []:
                if str(section).lower() not in headings:
                    rep.error(path, f"missing section '## {section}'")
            links = [str(x) for x in (fm.get("links") or [])]
            for need in spec.get("must_link") or []:
                if need == "ontology_entity":
                    ok = any(
                        re.fullmatch(r"ontology/entities/[^/]+\.ya?ml", x) and (root / x).exists()
                        for x in links
                    )
                elif need == "entity":
                    ok = any(
                        (x.startswith(("wiki/entities/", "ontology/entities/")))
                        and (root / x).exists()
                        for x in links
                    )
                else:
                    ok = any(need in x for x in links)
                if not ok:
                    rep.error(path, f"must link to an existing {need} in front matter 'links'")
        for x in fm.get("links") or []:
            if (root / str(x)).exists():
                continue
            if not_drawn(root, root / str(x)):
                rep.warn(path, f"front matter link '{x}' {NOT_DRAWN}")
            else:
                rep.error(path, f"front matter link '{x}' does not exist (paths are repo-relative)")
        scan_links(page, body)

    if index.exists():
        n = len(index.read_text(encoding="utf-8").splitlines())
        if n > 80:
            rep.warn("wiki/index.md", f"{n} lines; keep the entry page short (< 80)")
    for page in pages:
        if page.name in ("index.md", "log.md") or drawn_index:
            continue
        if page.resolve() not in linked_from_index:
            rep.warn(rel(root, page), "not linked from wiki/index.md")
    for name, data in entities.items():
        if data.get("wiki") and (root / str(data["wiki"])).resolve() not in reachable:
            rep.warn(str(data["wiki"]), f"entity page for {name} is not linked from any wiki page")


def draw_missing(root: Path) -> None:
    """Draw the ledgers kept as fragments whose drawn file is absent (a clean clone that has not
    run `make derived` yet), so that the lint reads them instead of reporting them missing. A drawn
    file that is there is read as it is; a ledger kept in one file is not touched."""
    if ledgers is None or not (root / "wiki").is_dir():
        return
    if any(not (root / rel).exists() for rel in ledgers.OLD_PATHS.values()):
        ledgers.cmd_draw(argparse.Namespace(root=str(root), quiet=True))


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("--root", default=None, help="repository root (default: auto-detect)")
    ap.add_argument("--strict", action="store_true", help="fail on warnings too")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args(argv)
    root = Path(args.root).resolve() if args.root else find_repo_root()

    draw_missing(root)
    rep = Report()
    entities = check_ontology(root, rep)
    check_wiki(root, rep, entities)

    if args.json:
        print(
            json.dumps(
                {"errors": rep.errors, "warnings": rep.warnings}, indent=2, ensure_ascii=False
            )
        )
    else:
        for e in rep.errors:
            print(f"ERROR {e['path']}: {e['message']}")
        for w in rep.warnings:
            print(f"warn  {w['path']}: {w['message']}")
        print(
            f"wiki-lint: {len(entities)} entities, {len(rep.errors)} errors, "
            f"{len(rep.warnings)} warnings"
        )
    return 1 if rep.errors or (args.strict and rep.warnings) else 0


if __name__ == "__main__":
    sys.exit(main())
