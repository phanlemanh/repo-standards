# repo-setup

Set up, adopt and audit repositories. Claude Code goes through decision layers with you, offers two
or three reasoned options at each, gets an independent critique, then builds and verifies the repo.

## Install

```
/plugin marketplace add phanlemanh/repo-standards
/plugin install repo-setup@repo-standards
```

Needs Python 3.11+ for the scripts, and git 2.38+ for the flow metrics of a team-level repo
(`tools/sdlc_metrics.py` uses `git merge-tree --write-tree`).

## How setup works

One flow, three depths, changeable at any layer:

- **Hand it to Claude**: recommended options throughout, one review at the end. Level `starter`.
- **Review each layer**: stop at every layer with a real choice.
- **Bring a design**: paste what you decided; Claude asks only about gaps and conflicts.

The ten layers are context, repo strategy, architecture, AI in the product, stack, domain, design,
quality, delivery, and agents and governance. Every option carries a label: `automated`, `partial`, or
`manual` (recorded with guidance, not built).

Decisions go to `setup-blueprint.yaml` with reasons and rejected options. `apply.py --from-blueprint`
builds from it. It records one setup session: `apply.py` only adds files, so changing the
architecture later is manual work. A tour file, `docs/START-HERE.md`, explains the result.

## Upgrading a repository

A repository keeps the files this plugin wrote, and `.repo-setup.json` records which release wrote
each. A newer release of the plugin does not reach a repository until someone upgrades it.

1. Update the plugin in Claude Code (`/plugin`).
2. Read `CHANGELOG.md` of this marketplace for every release between the one in the repository's
   `.repo-setup.json` and the new one. Each entry says what changes, and under "What breaks on
   upgrade" what will be red or different afterwards.
3. In the repository, on a branch, run `/repo-setup:doctor`. It shows what an upgrade would do
   before it does anything (`apply.py --dry-run`), and applies it when you agree. The run needs no
   arguments: it reads the choices from `.repo-setup.json`.
4. Read the result. Each file is one of:
   - `created`: new in this release.
   - `updated`: you had not changed it, so it was replaced.
   - `merged`: you had changed it, and your change and the new template fit together.
   - `marked`: both sides changed the same lines. The file holds conflict markers, the run ends
     with exit code 1, and `make check` is red at its `upgrade` step until the markers are gone.
     Choose in each place; keeping your own file whole is a valid choice.
   - `removed`: a file you deleted stays deleted.
   - `skipped`: sample code is laid when its layer arrives, never by a later run, since your own
     code may stand where the sample would go. `doctor` says when a layer is missing something
     its sample would have brought (`design_actions`, for a table of actions).
5. Run `make check`, then open one pull request with the upgrade and nothing else.

`base_unread` in the result means the template a file came from could not be read (no network):
run again online, or with `--base-from`. A `.repo-setup.json` that is not JSON, or that names a
preset, level, archetype, deploy target or capability this release does not know, stops the run
before anything is written and says which key.

## What you can configure

| Axis | Options |
| --- | --- |
| **Stack** | `ts-node`, `ts-api` (Fastify), `react-vite`, `python`, `fastapi`, `claude-plugin` (a Claude Code plugin marketplace) |
| **Archetype** | `service-api`, `modular-monolith`, or none |
| **Capability** | `ai` (tiers `call`, `workflow`, `agent`), `design` (React/Vite only), `mcp`, `github-agents` |
| **Deploy** | `container` |
| **Level** | `starter`, `team` |

`apply.py --list-options` lists them with when to use each.

### Design (React/Vite)

`--with design` adds the design floor. `tools/design_guards.mjs`, `tools/ui_select.mjs`,
`mk/design.mk`, `tests/App.test.tsx`, `tests/e2e/floor.spec.ts` and `tests/e2e/routes.ts` are owned
by the plugin: change them in the plugin and re-apply. A local edit costs the `design_guards_bite`
points in `doctor`. Screens and their states are listed once, in `src/screens.ts` (a path may have parts, such
as `/orders/:id`, with a real address to visit); the sample screen sits at `/example`. Its model is a
sample too: `ontology/entities/Item.yaml`, `ontology/roles.yaml` and `ontology/actions.yaml`, with an
action for each thing the screen does, so the check that every entity can be added, viewed, changed
and removed runs from the first day (`doctor`: `design_actions`). Sample code is laid when the layer
arrives: a later upgrade does not add it to a repository that already had the layer. The builder
reads one page, `.claude/rules/ui.md`, and `make ui-floor` is the fast loop. On a pull request in
CI, `ui-floor` runs only the screens the change reaches when the repository has design-assembly's
`tools/design-assembly/affected.mjs`; on the main branch, locally, and with `UI_FULL=1` it runs
every screen, and so it does whenever that command cannot answer or no test names a reached
screen. The data source's test
hook (`?scenario=`) answers only in the unit tests and the browser checks' own build, never in
`npm run build`; there it answers every request, so the checks never reach a real server.

### Plugin marketplaces

`--preset claude-plugin` is for a repository that ships Claude Code plugins. It is not an app, so it
gets no `package.json`, type checker, linter config, `.env.example`, ontology or wiki. It gets a
marketplace manifest, one sample plugin with a skill under `plugins/<name>/`, a manifest lint
(`tools/plugin_lint.py`), a one-command version bump for every manifest and the changelog
(`tools/bump_version.py`), shell tests, a `Makefile` (`setup`, `lint`, `test`, `check`, `validate`,
`bump`), a pinned Node version and CI that runs the checks and `claude plugin validate`. Level
`team` adds a workflow that publishes a GitHub Release for each version tag.

- `detect.py` suggests it when a repo has `.claude-plugin/marketplace.json` or plugin manifests.
- `--adopt` on an existing plugin repo adds only the shared basics. It never adds a sample plugin
  or tests, and never touches existing manifests.
- What does not fit this kind of repo is said, not hidden: `apply.py` lists it under
  "not applicable", the decision layers record it with a reason (architecture, AI, domain,
  design, delivery), and `doctor` lists those checks without scoring them.
- `doctor` adds checks only plugin repos need: manifests parse and agree on names; versions agree
  across manifests (or `--var plugin_versioning=independent`); no plugin uses the repository root
  as its source; descriptions stay within 1024 characters; a bump tool, a changelog and a CI step
  that validates manifests exist; with `--remote`, version tags have GitHub Releases.
- No archetype, `ai`, `design`, `mcp` or deploy layer applies; `github-agents` does.

### AI in the product

`--with ai --var ai_tier=call|workflow|agent` uses the official Anthropic SDK. The agent tier builds
tools from the ontology with the same permission checks as MCP, and brings a sample ontology. `make
check` needs no API key. `make eval` calls the real API and costs money, so it stays out of `make
check` and CI.

### Agents on GitHub

Off by default. `--with github-agents` at level `team` adds issue-to-PR agents, an independent
reviewer and auto-merge of low-tier PRs. It needs the Claude GitHub App, one secret and API spend.
This layer has not yet been run against a real Claude session.

## Skills

| Command | Use it for |
| --- | --- |
| `/repo-setup:new` | A new repo, through the decision layers |
| `/repo-setup:adopt` | A repo that already has code, in small safe steps |
| `/repo-setup:doctor` | A 0-100 score for the repo's kind (`--remote` also checks GitHub) |
| `/repo-setup:explain` | What a file or tool is, and why something was blocked |
| `/repo-setup:github` | GitHub settings, and agents on GitHub if enabled |

The plugin stops at setup. It runs when you call it and has no hooks. To build features with an
agent loop and acceptance gates, use a separate tool such as
[delivery-loop](https://github.com/phanlemanh/delivery-loop).

## Procedures generated into the repo

These live in `.claude/skills/` of each generated repo, next to the tools they use, and work without
this plugin. A plugin marketplace gets `/review-change` only, written for plugins:

| Command | Use it for |
| --- | --- |
| `/ontology-add` | Add or change a concept, action, role or personal data |
| `/wiki-ingest`, `/wiki-query`, `/wiki-health` | Record, look up and review project knowledge |
| `/review-change` | Independent review: intent, tests, domain, security, tier |

## What actually protects the repo

The rule behind every part: **people decide, machines check**. Nothing the plugin generates puts a
person in to check a change. A person appears where something is decided: a change to the rules
of the game, production, a secret. The full rule, where each part of it lives in the code and
what is still open: [docs/setup-principles.md](../../docs/setup-principles.md) (Vietnamese).

Two groups, with different strength:

- **Enforced by GitHub**, regardless of what an agent does, once `tools/github_setup.py --apply` has
  run: the ruleset (pull request, required checks, no force push), and CODEOWNERS for the files
  that are the rules. No approval is required for its own sake.
- **Enforced per tool call, inside a Claude session**: `.claude/settings.json` deny rules on
  reading secrets, and on nothing else. The machine may edit workflows at both levels. At team
  level a change to them or to `governance/` goes in a pull request of its own that a code owner
  decides: the `high` tier and the ruleset hold it. A starter repository has no branch rule, so
  nothing holds such a change there. The deny rules block silently and prevent mistakes, but are
  not a security boundary. A deny rule on `.env` does not stop a script from reading it. Which
  commands may run is left to Claude Code's own permission mode: the settings ask nothing and
  block no Bash command by pattern.

`governance/autonomy.yaml` sorts changes by who decides the merge: `low` needs no approval once
the required checks pass (with `github-agents`, auto-merge merges it), `medium` is merged by a
person because nothing proves it yet, `high` changes the rules and needs a code owner. Product
code starts at `medium`. Name the status check that proves a change (`proof.check`, for example
the evidence re-check of a feature loop) and it can be `low`: the check becomes required and the
person leaves.

The risk gate, the job `autonomy` of `.github/workflows/autonomy-gate.yml` at team level, reads
its rules from the base branch. A session turns auto-merge on for the pull requests it opens, and
the gate turns it off for one that is not `low`. The `doctor` score covers
local files unless you pass `--remote`, and it measures whether checks are in place, not whether the
code is right.

## Ontology

```
ontology/entities/*.yaml   concepts (types, enums, refs, subtypes with rules, pii: true)
ontology/actions.yaml      what can be done: input, output, roles, agent: allowed|confirm|forbidden
ontology/roles.yaml        roles and inheritance (including role "agent")
        │ make gen
        ├── types + ActionHandlers + can() + redactPII()   (TypeScript / Python)
        ├── contracts/openapi.json → POST /v1/actions/{name} (service-api) + breaking-change check
        └── MCP tools for AI agents (mcp) and the agent tier (ai): permission checks, input checks, PII masking
```

`make check` fails when the wiki or ontology is wrong, generated code is stale, the contract is out
of date or breaks compatibility, or a module crosses a boundary.

## Language

Code, identifiers, file names, commits and instructions for AI are English. Claude talks in
`conversation_language`. Documents for people follow `docs_language`.

## How it is built

```
scripts/apply.py      composes layers: core, stack, archetype, capability, deploy (starter, then team)
                      "+<file>/NN-part" builds a file from parts; mk/*.mk joins make check;
                      "[var=value]/" is a conditional folder; never overwrites; safe to re-run
scripts/blueprint.py  reads and checks setup-blueprint.yaml
scripts/doctor.py     scores against checklists/top-tier.toml, as the repo's kind (preset or detected)
scripts/detect.py     says what a folder is and suggests a preset
presets/ archetypes/ capabilities/ deploy/   each folder: preset.toml + starter/ + team/
```

Direct use:

```bash
python3 scripts/apply.py --target ../shop --preset fastapi --archetype service-api \
  --deploy container --level team --var "project_name=Shop" --var "description=Orders API" \
  --var owner=my-org --var license=Proprietary --dry-run
python3 scripts/doctor.py --target ../shop --remote
```

**Windows**: use WSL2, Git Bash with `choco install make`, or the dev container (level team).

## Customise for your team

- Standards: `checklists/top-tier.toml`. Agent autonomy: `governance/autonomy.yaml` in each repo
  (a person must change it).
- New stack, archetype, capability or deploy target: a folder with `preset.toml` (`extends`,
  `stacks`, `not_stacks`, `requires_level`, `when`, `capabilities`, `install`, `verify`), `starter/`
  and `team/`. A stack that is not an app declares what it leaves out of the shared core with
  `[[not_applicable]]` (`what`, `reason`, `paths`); the checklist and `layers.toml` name the same
  preset under `not_applicable`.
- Release: `python3 tools/bump_version.py minor`.
