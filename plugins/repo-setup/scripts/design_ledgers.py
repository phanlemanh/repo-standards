"""The design ledgers design-assembly writes, as doctor reads them from a repository.

design-assembly is the one writer of a repository's design ledgers; this setup only calls it
(docs/three-repo-boundaries.md). Doctor reads two things the plugin leaves in a repository, and runs
nothing of it:

- the ledgers a repository has from birth, the ones the plugin marks `with-the-floor` in its
  contract (docs/seam-contracts.md, section 6);
- the tool stamp, `design/tool-stamp.json`, which says which version of the plugin wrote the
  repository's copy of its tool.

A birth ledger is not missing when the plugin keeps it in another form (design-assembly 0.110.0,
contract): out of git, written again before anything reads it, as its tool data
`design/theme.json` says with a check of kind `untracked`; or, for the screens, as the folder
`design/screens/` with `_shared.yaml`. A clean checkout has neither copy on disk.

The version of the installed plugin is given by the caller (`--design-assembly-version`): this
script does not look for plugins on the machine. The notice is never scored.

Only the Python standard library is used (Python 3.11+).
"""

from __future__ import annotations

import json
import re
import subprocess
from pathlib import Path

# Read from design-assembly 0.110.0, unchanged since 0.59.0 (tests/fixtures/design-assembly/seam.json).
BIRTH_LEDGERS = (
    "design/decisions.yaml",
    "design/tokens.json",
    "design/component-registry.json",
    "design/column-types.json",
    "design/states.json",
    "design/screen-sizes.json",
    "design/screens.yaml",
)
TOOL_STAMP = "design/tool-stamp.json"
TOOL_DATA = "design/theme.json"
UNTRACKED = "untracked"
# A ledger kept as a folder: the folder holds this file (contract, the screens ledger).
FOLDER_FORM = {"design/screens.yaml": "design/screens/_shared.yaml"}
# A birth ledger that holds one decision of the plugin's (its apply.mjs proposes state-matrix with the
# states ledger as its check; its adopt.mjs ties display-kind to the column types). A repository that
# holds that decision with a check of its own, a row of design/decisions.yaml whose check is not the
# plugin's tool, keeps the rule in one place: the ledger is not missing, and writing it would make a
# second source (measured on onehub-inventory, 2026-12-02: no command of the plugin writes either).
HELD_BY = {"design/states.json": "state-matrix", "design/column-types.json": "display-kind"}
DECISIONS = "design/decisions.yaml"
PLUGIN_TOOL = "tools/design-assembly/"
LAY = "/design-assembly:adopt"
UPGRADE = "/design-assembly:upgrade"


def applies(root: Path, caps: set[str]) -> bool:
    """A repository with the design floor, or one design-assembly already wrote its tool into."""
    return "design" in caps or (root / TOOL_STAMP).is_file()


def _version(text: str | None) -> tuple[int, ...] | None:
    match = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)", text or "")
    return tuple(int(n) for n in match.groups()) if match else None


def stamp_version(root: Path) -> str | None:
    """The version the tool stamp names, or None when there is no stamp or it cannot be read."""
    try:
        version = json.loads((root / TOOL_STAMP).read_text(encoding="utf-8")).get("version")
    except (OSError, ValueError, AttributeError):
        return None
    return str(version) if version else None


def kept_out_of_git(root: Path) -> set[str]:
    """The files the plugin's tool data says it keeps out of git. Nothing when it cannot be read."""
    try:
        checks = json.loads((root / TOOL_DATA).read_text(encoding="utf-8")).get("checks") or {}
    except (OSError, ValueError, AttributeError):
        return set()
    if not isinstance(checks, dict):
        return set()
    found = set()
    for value in checks.values():
        for check in value if isinstance(value, list) else [value]:
            if not isinstance(check, dict) or check.get("kind") != UNTRACKED:
                continue
            if isinstance(check.get("file"), str):
                found.add(check["file"])
    return found


# The forms a check of the decision ledger is written in (the plugin's checks.md and ledger.mjs):
# test:<path> or e2e:<path>, whose file names the decision with `decision:<id>`; tool:<path>, a tool
# the gate runs; <lint>:<rule>, a rule of the repository's lint. A judgment has no check.
CHECK_FORM = re.compile(r"^(test|e2e|tool|eslint):(\S+)$")


def _scalar(value: str) -> str:
    """A YAML scalar as written on one line: its comment and its quotes taken off."""
    value = value.strip()
    if value[:1] in ("'", '"'):
        quote = value[0]
        close = value.find(quote, 1)
        return value[1:close] if close > 0 else ""
    return re.split(r"\s+#", " " + value, maxsplit=1)[0].strip()


def holds(root: Path, decision: str, kind: str, check: str) -> bool:
    """Whether a row holds its decision with a proof of the repository's own: a check in one of the
    plugin's forms, not the plugin's tool, whose file is there (and, for a test, names the
    decision). A judgment, a check in no form, and a file that is not there hold nothing."""
    if kind.lower() == "judgment":
        return False
    form = CHECK_FORM.match(check)
    if not form:
        return False
    prefix, target = form.groups()
    if prefix == "eslint":
        return True
    # The path as the repository resolves it: inside its root, and compared with the plugin's tool
    # only once `./`, `..` and links are resolved.
    base = root.resolve()
    try:
        place = (base / target).resolve()
        inside = place.relative_to(base).as_posix()
    except (OSError, ValueError):
        return False
    if inside.startswith(PLUGIN_TOOL) or not place.is_file():
        return False
    if prefix in ("test", "e2e"):
        try:
            text = place.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            return False
        return re.search(rf"(?<![\w-])decision:{re.escape(decision)}(?![\w-])", text) is not None
    return True


def held_otherwise(root: Path) -> set[str]:
    """The decisions of HELD_BY the decision ledger holds with a proof of the repository's own
    (holds). Read as text, row by row (`- id:` opens a row): nothing when the ledger cannot be
    read."""
    try:
        text = (root / DECISIONS).read_text(encoding="utf-8")
    except OSError:
        return set()
    held: set[str] = set()
    row, kind, check = None, "", ""
    for line in text.splitlines() + ["- id: <end>"]:
        opened = re.match(r"^\s*-\s+id:\s*(.+)$", line)
        if opened:
            if row in HELD_BY.values() and holds(root, row, kind, check):
                held.add(row)
            row, kind, check = _scalar(opened.group(1)), "", ""
            continue
        found = re.match(r"^\s+(kind|check):(.*)$", line)
        if found and row:
            if found.group(1) == "kind":
                kind = _scalar(found.group(2))
            else:
                check = _scalar(found.group(2))
    return held


def missing(root: Path) -> list[str]:
    """The birth ledgers the repository has in no form."""
    derived = kept_out_of_git(root)
    held = held_otherwise(root)
    return [p for p in BIRTH_LEDGERS
            if not (root / p).exists() and p not in derived
            and not (p in FOLDER_FORM and (root / FOLDER_FORM[p]).is_file())
            and HELD_BY.get(p) not in held]


def report(root: Path, installed: str | None) -> dict:
    """Missing birth ledgers, the stamp, and whether it is behind the installed plugin. `behind` is
    None when either version is unknown: nothing is guessed. `next` is the plugin's command that
    brings the tool up, only when the stamp is behind."""
    stamp = stamp_version(root)
    have, want = _version(stamp), _version(installed)
    behind = None if have is None or want is None else have < want
    return {
        "missing": missing(root),
        "stamp": stamp,
        "installed": installed,
        "behind": behind,
        "next": UPGRADE if behind else None,
    }


def lines(found: dict) -> list[str]:
    """The notice as doctor prints it, or nothing when there is nothing to say."""
    out = []
    if found["missing"]:
        out.append(f"birth ledgers missing ({len(found['missing'])}): {', '.join(found['missing'])}; "
                   f"design-assembly lays them ({LAY})")
    if found["behind"]:
        out.append(f"tool stamp {found['stamp']} is behind the installed plugin "
                   f"{found['installed']}: {UPGRADE}")
    if found["stamp"] and not found["installed"]:
        out.append(f"tool stamp {found['stamp']}; the installed version of design-assembly was not "
                   "given (--design-assembly-version, from `claude plugin list --json`), so "
                   "whether the stamp is behind is not known")
    return out


# A repository with screens, read by the machine (owner's answer of 2026-12-02 to question (a) of
# docs/superpowers/specs/2026-12-02-design-system-from-setup-design.md): its package file declares
# one of these frameworks, or design-assembly already wrote its tool into it. Any preset, set up
# with `new` or `adopt`.
SCREEN_PACKAGES = ("react", "next", "vue", "svelte")
GATE_TOOL = "tools/design-assembly/check.mjs"
# A repository with no Makefile that includes mk/*.mk: the plugin keeps its gate as a script of the
# package file under one of these names, running exactly this command (host-strings.json,
# check-script and script-runs-check; test 51m pins both against it).
GATE_SCRIPTS = ("design:check", "design-assembly:check")
GATE_COMMAND = "node tools/design-assembly/check.mjs"
# Where the plugin finds the stylesheet it builds on (its status.mjs, missingFloor; styles.mjs,
# findStylesheet): the one its tool data names, the one components.json names, else this one.
DEFAULT_STYLESHEET = "src/index.css"
THEME = "design/theme.json"  # the plugin's tool data
PLUGIN_KEY = "design-assembly@design-assembly"
DECLARES_ROW = "repo-declares"
INIT = "/design-assembly:init"


def has_screens(root: Path) -> bool:
    """A repository with screens: the package file declares a screen framework, or the plugin's
    tool stamp is there."""
    if (root / TOOL_STAMP).is_file():
        return True
    try:
        pkg = json.loads((root / "package.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return False
    if not isinstance(pkg, dict):
        return False
    names: set[str] = set()
    for key in ("dependencies", "devDependencies"):
        if isinstance(pkg.get(key), dict):
            names |= set(pkg[key])
    return any(name in names for name in SCREEN_PACKAGES)


def _json(path: Path) -> dict:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}
    return data if isinstance(data, dict) else {}


def plugin_floor(root: Path) -> str | None:
    """None when design-assembly can work in the repository: it already wrote its tool there, or
    there is a stylesheet it builds on. Otherwise why not: the plugin's init says the same and lays
    nothing, so asking for its gate would be a dead end."""
    if (root / TOOL_STAMP).is_file():
        return None
    named = _json(root / THEME).get("stylesheet")
    tailwind = _json(root / "components.json").get("tailwind")
    declared = tailwind.get("css") if isinstance(tailwind, dict) else None
    for sheet in (named, declared, DEFAULT_STYLESHEET):
        if isinstance(sheet, str) and sheet and (root / sheet).is_file():
            return None
    return ("a repository with screens that design-assembly has no route for yet: no stylesheet "
            "it builds on (the one design/theme.json or components.json names, or src/index.css), "
            "so its init lays nothing here")


def _script_gate(root: Path) -> str | None:
    """The package script that holds the plugin's gate, or None."""
    scripts = _json(root / "package.json").get("scripts")
    if not isinstance(scripts, dict):
        return None
    return next((name for name in GATE_SCRIPTS
                 if isinstance(scripts.get(name), str) and scripts[name].strip() == GATE_COMMAND),
                None)


def _includes_mk(root: Path) -> bool:
    try:
        text = (root / "Makefile").read_text(encoding="utf-8")
    except OSError:
        return False
    return re.search(r"^-?include mk/\*\.mk", text, re.M) is not None


def gate_joined(root: Path) -> tuple[bool, str]:
    """Whether the repository runs design-assembly's gate. With a Makefile that includes mk/*.mk:
    `make check-quick`, the light tier CI runs on every push, runs it (a dry run of make: nothing
    of the plugin runs). Without one the plugin keeps the gate as a script of the package file."""
    if not _includes_mk(root):
        script = _script_gate(root)
        if script:
            return True, ""
        return False, ("no Makefile that includes mk/*.mk, and no package script "
                       f"({' or '.join(GATE_SCRIPTS)}) runs {GATE_COMMAND}")
    try:
        proc = subprocess.run(["make", "-n", "check-quick"], cwd=root, capture_output=True,
                              text=True, timeout=120)
    except (OSError, subprocess.SubprocessError) as exc:
        return False, f"make -n check-quick could not run: {exc}"
    if GATE_TOOL in proc.stdout:
        return True, ""
    if proc.returncode != 0:
        return False, "make -n check-quick failed: " + (proc.stderr.strip().splitlines() or ["?"])[-1]
    return False, f"make check-quick does not run {GATE_TOOL}"


def declared(root: Path) -> tuple[bool, str]:
    """Whether the repository settled what it declares: .claude/settings.json enables the plugin,
    or the owner answered the plugin's question repo-declares (a row of design/decisions.yaml,
    which a refusal writes too). The setup never writes that entry; the plugin's init does."""
    try:
        settings = json.loads((root / ".claude/settings.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        settings = {}
    enabled = settings.get("enabledPlugins") if isinstance(settings, dict) else None
    if isinstance(enabled, dict) and enabled.get(PLUGIN_KEY) is True:
        return True, ""
    try:
        ledger = (root / "design/decisions.yaml").read_text(encoding="utf-8")
    except OSError:
        ledger = ""
    if re.search(rf"^\s*-?\s*id:\s*[\"']?{re.escape(DECLARES_ROW)}[\"']?\s*$", ledger, re.M):
        return True, ""
    # The owner may have answered on the plugin's waiting list, and init not run again since: the
    # answer is then in the question's file, and only that run writes the row and the entry.
    question = _json(root / f"design/waiting/{DECLARES_ROW}.json")
    answer = question.get("answer")
    if isinstance(answer, str) and answer.strip():
        when = question.get("on")
        return False, (f"{DECLARES_ROW} was answered ({answer.strip()}"
                       f"{', on ' + str(when) if when else ''}) but {INIT} has not run since, so "
                       f"neither the row nor the entry is written: run {INIT} again; do not answer "
                       "the question again")
    return False, (f"{PLUGIN_KEY} is not declared and {DECLARES_ROW} is not answered: run {INIT}, "
                   "answer it on /design-assembly:decide, then run it again: that run writes the "
                   "answer")
