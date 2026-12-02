---
name: adopt
description: Bring an existing codebase up to the top-tier standard step by step — without breaking it, replacing its tools, or adding sample code — including AGENTS.md/CLAUDE.md, ontology/ and wiki/ seeded from the real code. Use when the user wants to standardise, modernise, clean up or make AI-ready a repo that already has code.
---

# Adopt the standard in an existing repository

Existing code has history and working tools. Your job is to add what is missing and
reconcile what overlaps, in small reviewable steps, never to impose a rewrite.

Scripts: `${CLAUDE_PLUGIN_ROOT}/scripts/` (or `scripts/` two levels above this SKILL.md).

## 1. Baseline
- `detect.py --target <repo>` → stack, tools, previous setup.
- `doctor.py --target <repo> --json` (and `--level team` for shared repos) → score before.
- Make sure the working tree is clean (`git status`). If not, ask the user to commit or
  stash first, so every change you make is reviewable on its own.
- Suggest a branch: `chore/adopt-repo-standard`.

## 2. Interview (short)
Same as `/repo-setup:new` (name, description, owner, license — read them from package.json /
pyproject / README / git remote first and only confirm), plus:
- Which level (`starter` / `team`)?
- Anything that must not change (deploy pipeline, a custom lint config, a release tool)?

If the stack has no preset (Go, Rust, Java…), skip to step 5 and work from the doctor list.

If `detect.py` suggests `claude-plugin`, the repo ships Claude Code plugins: follow
"Plugin marketplaces" below instead of steps 4b and 5.

Pick archetype / capabilities / deploy target the same way as `/repo-setup:new` (purpose questions,
`apply.py --list-options`), but only when the existing code already has that shape — e.g. do
not add `modular-monolith` to a codebase without modules; propose it as a later refactor.

## 3. Plan with --adopt
Run `apply.py --target <repo> --preset <p> --level <l> --adopt --var ... --dry-run --diff --json`.
Explain the plan in plain words:
- **created**: missing files that will be added;
- **skipped**: preset files not added because the repo already has an equivalent
  (e.g. its own `.eslintrc`) or because they are sample code;
- **merged**: `.gitignore` / `.gitattributes` get only the missing lines;
- **conflict / kept**: existing files left exactly as they are. A conflict on an `mk/` file
  that joins checks to `make check` leaves those checks out: the run names them and ends
  with exit code 1. Give the repository's file another name in `mk/` and run again.
Ask for the go-ahead, then run without `--dry-run`.

## 4. Reconcile what the preset could not add mechanically
Do these by hand, one at a time, each with the user's OK, and keep the repo's tools:
- **Makefile targets** (`setup lint typecheck test gen ontology check`): if the repo has
  no Makefile, the preset's one calls npm scripts / uv commands that may not exist yet —
  add the missing scripts (e.g. `"typecheck": "tsc --noEmit"`) or adapt the targets to
  the tools the repo already uses (jest instead of vitest, poetry instead of uv…).
- **Python**: add `[tool.ruff]`, `[tool.mypy]`, `[tool.pytest.ini_options]` to the existing
  `pyproject.toml` only if the repo has no equivalent config.
- **Strictness**: turning on `strict` (tsconfig/mypy) or a new linter in an old codebase can
  produce hundreds of errors. Measure first (run it once, count), then propose: enable now
  and fix, enable with a baseline/ignore list, or schedule as a separate PR. Never mass-edit
  code just to silence a new rule without asking.
- **CI**: if the repo has its own workflow, add `make check` (or the missing steps) to it
  instead of a second pipeline.
- **AGENTS.md / CLAUDE.md**: if one already exists, merge the preset's sections
  (commands, rules, after-a-task) into it instead of replacing it. Take them from the `AGENTS.md`
  that `apply.py --dry-run --diff` shows, never from the plugin's template fragments: those carry
  the plugin's own `<!-- kept: … -->` marks, which must not reach a repository.

## 4b. Decisions

Use the layers in `../new/references/layers/` for anything the user wants to decide, and
record them in `setup-blueprint.yaml`. The `ai` layer is always `manual` here: do not add the `ai`
capability, because it would add sample code. Guide the user through adding what they need.

## 4c. Design ledgers (a repository with screens)

The design-assembly plugin writes a repository's design ledgers and its own entry in
`.claude/settings.json`; this setup only calls it. A repository has screens when its `package.json`
declares `react`, `next`, `vue` or `svelte`, or it already has the plugin's tool stamp
(`design/tool-stamp.json`), whatever its stack. When it has screens and the plugin is available in
this session (its `/design-assembly:` skills are listed), once the Makefile of step 4 reads
`mk/*.mk`:

1. Run its init, `/design-assembly:init`, without `--starter`: a person is here. It detects what the
   repository has, shows one draft and puts its question `repo-declares` on the plugin's waiting
   list; the plugin writes that entry of the settings once the owner answered, never this setup.
2. Then act on the route it names, and add no stop of your own:
   - `adopt`: run its adopt, `/design-assembly:adopt`, without `--starter`, which runs its audit,
     `/design-assembly:audit`, first: an existing repository keeps its own values, and what only a
     person can decide goes on the plugin's waiting list.
   - `new` or `upgrade`: do not start it here. The guide asks the person layer by layer, and the
     upgrade shows its preview before it writes: both are the person's to start. Name it once in
     the report of step 6, to run now or later.
   - `nothing`: say in one line what the plugin printed (for one, that it has no design floor to
     build on here), and go on.

What only a person can decide stays on the plugin's waiting list: never answer it yourself, pass no
flag on your own judgment, and go on.

When the plugin is not available, say in one line what is missing and how to get it
(`/plugin marketplace add phanlemanh/design-assembly`, then
`/plugin install design-assembly@design-assembly`), and go on. Never write its ledgers yourself.

## 5. Seed the domain model from the real code
Read the main models/schemas/types (ORM models, DB migrations, API schemas). Propose the
3–7 core entities with definitions, properties and relations, confirm with the user, then
write them following `.claude/skills/ontology-add/SKILL.md` (glossary, `ontology/entities/*.yaml`,
`relations.yaml`, `wiki/entities/*.md`). Record the adoption itself as
`wiki/decisions/0002-adopt-repo-standard.md` and a log entry: `make log m="adopted the repo standard"`
(it writes one file in `wiki/log/`; never edit the drawn `wiki/log.md`). If the repo already keeps
`wiki/log.md` or `wiki/index.md` in git, leave them as they are and edit them in place.
Do not replace existing hand-written types with generated ones in this PR — note it as a
follow-up.

## Plugin marketplaces (`claude-plugin`)

- No archetype, `ai`, `mcp` or deploy layer applies. Ontology and wiki do not apply either: say the
  reason from the `not_applicable` list of the plan and of `doctor.py`, and skip step 5. Do not
  force them in; the repo keeps its own glossary and decision records.
- The plan never adds a sample plugin, a marketplace manifest or sample tests to a repo that has
  its own, and never touches existing manifests.
- If plugins are released on their own schedule, add `--var plugin_versioning=independent`.
  Otherwise `doctor` expects one version across all plugins.
- After applying, adapt by hand, each with the user's OK: point the Makefile's `test` target at
  the suites the repo already has; add `claude plugin validate .` and `python3 tools/plugin_lint.py`
  to the existing CI workflow rather than adding a second one.
- Findings that change what users install are separate, reviewed changes, never part of the
  adoption commit: a plugin whose `source` is the repository root (it must move into its own
  folder, which changes paths), an over-long `description`, versions that disagree.

## 6. Verify and report
- Run the preset install commands that apply (lockfile already present → `make setup`).
- `make check` must pass, or every remaining failure is explained with a plan.
- `doctor.py` again: show the score before → after and what is left.
- Offer one commit per logical step (config, CI, docs/agent guide, ontology+wiki) so the
  PR is easy to review.
- When step 4c ended on design-assembly's route `new` or `upgrade`, offer it once, now or later:
  `/design-assembly:new` (its guide, which asks the person layer by layer) or
  `/design-assembly:upgrade` (its preview first). Either answer is fine; never answer its questions.
- At level `team`, end with the work outside the repository: `python3 tools/outside.py status`,
  as in step 7 of `/repo-setup:new`. An existing repository often has settings, variables and keys
  already: add a row to `ops/outside.toml` for each one it uses, so `status` checks them.
