"""The lines an upgrade prints of its own when it changes where governance/autonomy.yaml calls a person.

The list of files an upgrade changed does not say that a person is no longer called somewhere. Each
change of that kind gets one line, with the switch that keeps the person there. apply.py prints them
for the policy file only, when the upgrade updated, merged or marked it. In a marked policy only a line
that moved outside the conflict markers counts: a line between them is the repository's to settle.

Only the Python standard library is used (Python 3.11+).
"""

from __future__ import annotations

import re

POLICY_FILE = "governance/autonomy.yaml"
SKILL = ".claude/skills/autonomy-change/SKILL.md"
POLICY_DEFAULT = re.compile(rb"(?m)^default:[ \t]*([A-Za-z]+)[ \t]*$")
TEST_RULE = re.compile(rb"(?m)^[ \t]+test_deletions_raise_to:[ \t]*([A-Za-z]+)[ \t]*$")
CLAUDE_ALL = re.compile(rb'(?m)^[ \t]*-[ \t]*"\*\*/\.claude/\*\*"[ \t]*(#.*)?$')
CLAUDE_SETTINGS = re.compile(rb'(?m)^[ \t]*-[ \t]*"\*\*/\.claude/settings\*"[ \t]*(#.*)?$')
CONFLICT = re.compile(rb"(?ms)^<<<<<<< .*?^>>>>>>> [^\n]*\n?")


def _value_moved(pattern: re.Pattern[bytes], before: bytes, after: bytes, old: bytes, new: bytes) -> bool:
    found = [pattern.search(text) for text in (before, after)]
    return bool(found[0] and found[1] and found[0].group(1) == old and found[1].group(1) == new)


def _default_note(before: bytes, after: bytes) -> str | None:
    """Since 0.11.1: the merge policy moved from medium to low, so product code merges with no person."""
    if not _value_moved(POLICY_DEFAULT, before, after, b"medium", b"low"):
        return None
    return (f"{POLICY_FILE}: default is now low: product code merges once the required checks pass, "
            f"with no person. To keep a person there, set default: medium, in a pull request of its "
            f"own ({SKILL})")


def _test_rule_note(before: bytes, after: bytes) -> str | None:
    if not _value_moved(TEST_RULE, before, after, b"medium", b"low"):
        return None
    return (f"{POLICY_FILE}: rules.test_deletions_raise_to is now low: a change that removes or "
            "rewrites test code merges once the required checks pass, with no person. To keep a person "
            f"there, set rules.test_deletions_raise_to: medium, in a pull request of its own ({SKILL})")


def _claude_note(before: bytes, after: bytes) -> str | None:
    if not (CLAUDE_ALL.search(before) and not CLAUDE_ALL.search(after) and CLAUDE_SETTINGS.search(after)):
        return None
    return (f"{POLICY_FILE}: high no longer names **/.claude/**: skills, rules, commands and agents "
            "under .claude/ follow the default tier, and .claude/settings* stays high. To keep a person "
            f'there, put "**/.claude/**" back under high, in a pull request of its own ({SKILL})')


def policy_notes(key: str, before: bytes, after: bytes) -> list[str]:
    """The lines for an upgrade that turned `before` into `after`; [] for any file but the policy."""
    if key != POLICY_FILE:
        return []
    settled = CONFLICT.sub(b"", after)
    found = (note(before, settled) for note in (_default_note, _test_rule_note, _claude_note))
    return [line for line in found if line]
