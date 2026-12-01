## Autonomy tiers

`governance/autonomy.yaml` says who decides that a change may merge. `low` needs no approval once the
required checks pass. `medium` is merged by a person. `high` changes the rules of the game and
needs a code owner.

- A tier is never a reason to stop and ask before you work: when to stop is decided by the
  workflow that drives you. Do the work, open the pull request, and say in it what a person has to
  decide. `python3 tools/autonomy.py --base origin/main` shows the tier and the file behind it. <!-- kept: word -->
- A change to `governance/`, to the machine's settings and instructions, or to the tools that hold
  the tier changes the rules of the game: it is `high`, and a code owner decides it. So is a change
  to CI or `make check` that takes something away from what the checks run; adding a job, a step
  or a target is not. <!-- kept: autonomy-gate -->
- When the work needs such a change, draft it in a pull request of its own, with nothing else in
  it, and never merge it yourself. To change who decides a merge (`governance/autonomy.yaml`),
  follow `.claude/skills/autonomy-change/SKILL.md`. <!-- kept: word -->
- When you open a pull request, turn auto-merge on for it with the method `merge_method` in
  `governance/autonomy.yaml` names: `gh pr merge <number> --auto --squash` or `--merge`. GitHub
  merges it once the required checks pass. For a change that is not `low`, the required check
  `autonomy` turns it off and stays red until it is off. Where the policy says `auto_merge: false`,
  turn nothing on: a person presses merge. <!-- kept: autonomy-gate -->
- Do not merge a pull request yourself, and do not turn auto-merge on again for one the gate held
  back: a `medium` or `high` merge is a person's decision. <!-- kept: word -->
- Never delete or weaken a test to get green, and never loosen an `agent:` setting in `ontology/`
  on your own. <!-- kept: autonomy-gate -->
