---
name: autonomy-change
description: Change how much this repository lets the machine do on its own (governance/autonomy.yaml), from what the user says in plain words, as a pull request of its own that a code owner decides. Use when the user asks to let something merge without them, to make something wait for them, to name the check that proves a change, to require a check before merging, or to change who decides.
---

# Change the autonomy of this repository

The user says in words what they want: "let the docs merge on their own", "the browser suite must
pass before anything merges", "make Lan a decider". You draft the change; a code owner decides it.
A change to `governance/autonomy.yaml` changes the rules of the game: it is `high`.

## 1. Find the one key

| The user says                                        | The key in `governance/autonomy.yaml`                                                             |
| ---------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| product code waits for a person again                | `default: medium`, with who under `owners.medium`                                                 |
| product code merges on its own again                 | `default: low` (what a repository is born with)                                                   |
| X waits for a person                                 | `default: medium`, and list under `low` what may still merge on its own (one path alone: not yet) |
| X merges on its own once the checks pass             | add the path of X to `low`                                                                        |
| check C must pass before anything merges             | add C to `required_checks`                                                                        |
| check C proves that a change does what it should     | `proof.check: "C"`: required, and the reviewer agent is not run again                             |
| who decides a change to the rules, or the rest       | `owners.high` (the rules), `owners.medium` (the rest); "make Lan a decider" is usually both       |
| dependency updates of one semver level               | `rules.dependency_updates`                                                                        |
| one commit per pull request, or the branch's commits | `merge_method`                                                                                    |
| nothing merges on its own; a person's word merges it | `auto_merge: false`                                                                               |
| an agent reviews every pull request                  | `review: agent` (needs github-agents; not next to `proof.check`)                                  |
| a removed or disabled test waits for a person        | `rules.test_deletions_raise_to: medium`                                                           |
| a Claude skill or rule waits for a person            | add `"**/.claude/**"` to `high`                                                                   |

- One request is one change: one key, or both lists of `owners` for a new decider. When the words
  fit more than one change, or none, name the keys they could mean and what each would do, and let
  the user say which: the intent is theirs.
- `high` is for the rules of the game only (the policy, the machine's settings and instructions, the
  tools that hold the tier, the files that are only gates). Do not put
  a product path in `high` because its name sounds risky: a product path that should wait for
  a person is `medium`.
- `tests/**` and the test patterns in `low` stay. A changed test merges like any other change; to
  have a removed or disabled test wait for a person, set `rules.test_deletions_raise_to: medium`.

## 2. Draft it on a branch of its own, in a worktree of its own

The user's own checkout, its branch and anything not committed in it, stay as they are:

```bash
git fetch origin
wt="${TMPDIR:-/tmp}/autonomy-<short-name>"
git worktree add "$wt" -b autonomy/<short-name> origin/HEAD
cd "$wt"
```

`origin/HEAD` is the default branch of the remote. Where it is not set (a repository pushed rather
than cloned), `git remote set-head origin --auto` sets it.

In the worktree, change that one key, and nothing else in the repository. Keep the comments of the
file. Every command below runs in the worktree.

## 3. Run the policy check

```bash
make codeowners
make governance
```

`make governance` refuses a policy it cannot use: a proof that is one of the setup's own
checks, a check name that is not a
name. When it refuses, show its words to the user and open no pull request. Then drop the draft,
from the user's checkout:

```bash
cd -
git worktree remove --force "$wt"
git branch -D autonomy/<short-name>
```

## 4. Show before and after

- The line or lines of the key as they were, and as they are now.
- For a path the user named, the tier with each policy:

  ```bash
  git show origin/HEAD:governance/autonomy.yaml > "${TMPDIR:-/tmp}/autonomy.before.yaml"
  python3 tools/autonomy.py --policy "${TMPDIR:-/tmp}/autonomy.before.yaml" --files <path>
  python3 tools/autonomy.py --files <path>
  ```

- When the key is `proof.check`, `required_checks`, `merge_method` or `owners.high`, it changes
  GitHub too: say that `python3 tools/github_setup.py` shows what its next `--apply` sets, after the
  merge. For `owners.high`: one account means no code owner review (the owner's merge decides);
  two or more bring the review back; the first is the `production` approver. Until that run, the
  ruleset on GitHub stays as it was.
- `.github/CODEOWNERS` changes with the policy; say which lines.

## 5. Open the pull request, then stop

```bash
git add governance/autonomy.yaml .github/CODEOWNERS
git commit -m "chore(governance): <what changes, in the user's words>"
git push -u origin autonomy/<short-name>
gh pr create --title "<the commit title>" --body-file <the body>
cd -
git worktree remove "$wt"
```

The body has the user's words, the before and after of step 4, the row of the autonomy card that
holds it ("The rules change"), and one line: "A code owner decides this pull request. In a repository
with one owner, merging it is the decision."

Your part ends with the link to the pull request. On your own, do not merge it and do not turn on
auto-merge for it: it is `high`, and the decision is the code owner's. When the person tells you to
merge this pull request, after the pull request named that row, that word is the decision: merge it
with the repository's `merge_method`.
