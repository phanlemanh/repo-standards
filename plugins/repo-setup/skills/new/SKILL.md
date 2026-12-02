---
name: new
description: Set up a new or empty repository through decision layers — context, repo strategy, architecture, AI in the product, stack, domain, design, quality, delivery, agents — with two or three reasoned options at each layer, independent critique and an automated build. Works for newcomers who hand everything to Claude and for professionals who bring their own choices. Use when the user wants to create, scaffold, bootstrap or standardise a repo or project.
---

# Set up a repository through decision layers

One flow for everyone; only the number of stops differs. A newcomer may not know what a linter is.
A professional may arrive with half the design done and wants gaps found and choices challenged.

Scripts are in `${CLAUDE_PLUGIN_ROOT}/scripts/` (if the variable is not expanded, use the `scripts/`
folder two levels above this file): `detect.py`, `apply.py`, `doctor.py`, `blueprint.py`.

## Language

Code, file names, commits and identifiers are always English. Set `conversation_language` from the
language the user writes in, and talk in it, translating option labels. Progress lines during a
long step (building, installing, checking) are in it too. Set `docs_language` to the same unless
the user says otherwise. Keep technical words such as repo, commit, CI as they are and
explain each one the first time you talk to a newcomer.

## 1. Check the machine

Run `python3 --version` first. Below 3.11, the scripts cannot run: say so in plain words, offer to
install a newer Python (the old one stays), and ask before installing. Then run
`detect.py --target <repo>`.

- `setup-blueprint.yaml` exists and its `status` is not `applied`: resume from the first layer that
  is `pending` or `needs_review`.
- The folder has code and no `previous_setup`: switch to `/repo-setup:adopt`.

## 2. Show the whole picture

List the layers from `references/layers.toml` with their state (already known, to decide, nothing
to decide, not applicable to this kind of repo) in a short list. Invite the user to paste anything they have already decided, in any
form. Mark what they give as `source: user`.

## 3. Choose the depth

Infer it; ask only if unclear. It can change at any layer.

- **Hand it to Claude**: no technical preferences stated. Take the recommendation at every layer and
  stop only at the final review. Default level is `starter`. Do not ask the user to choose a level.
- **Review each layer**: stop at every layer with a real choice.
- **Bring a design**: fill the layers from what they pasted, and ask only about gaps and conflicts.

## 4. Go through the layers

For each layer, read `references/layers/<id>.md` and run this loop:

1. **Framing**: one sentence on what this layer decides and what earlier layers imply.
2. **Analysis**: two or three options, each with why, trade-off, when it is wrong, and its label.
   Recommended option first. Use AskUserQuestion when available. Never offer an option without its
   label, and never imply that a `manual` option will be built.
3. **Refine**: the user picks, edits or asks. Name what the choice leaves undecided.
4. **Decide**: write it to `setup-blueprint.yaml`, then run `blueprint.py dependents <layer>` and mark
   any layer in that list that is `decided` or `not_applicable` as `needs_review`. Revisit those layers.

A layer that does not apply to the chosen stack (`blueprint.py not-applicable <preset>`, for example
ontology and wiki for a plugin marketplace) is never dropped silently: say its reason in one line,
record `status: not_applicable` with that reason as `why`, and do not build it.

A layer with only one sensible answer gets one line, no question. Keep the blueprint `status` at
`designing`. Check it with `blueprint.py check setup-blueprint.yaml`.

## 5. Final review

1. Get an independent critique using `references/critic.md`.
2. Show a summary by layer, the critique, and `apply.py --from-blueprint setup-blueprint.yaml
   --dry-run`, including any `manual` items and `conflict` files. At level `team`, add one line:
   product code merges once the required checks pass, and `make autonomy` shows how to have a
   person merge it instead.
3. On approval, set `status: approved`.

## 6. Build without stopping

1. `apply.py --from-blueprint setup-blueprint.yaml --json`.
2. Run `next_commands.install` in order. A missing tool: install it or say exactly how.
   Windows needs WSL2, Git Bash with make, or the dev container.
3. If the user described their domain, write it following
   `.claude/skills/ontology-add/SKILL.md`, replacing the sample ontology
   if there is one, then write the handlers, and update the sample tests and `evals/` that name the
   sample actions. `make gen`. Skip this step when the `domain` layer is not applicable.
   If the `design` capability is on, translate the text in `src/lib/labels.ts`, `src/example/` and
   `design/behaviors.md` into `docs_language`. When you write the domain, record the synonyms to
   avoid in `design/terms.json`.
4. If the repository has screens, call the design-assembly plugin: it writes the design ledgers,
   this setup only calls it. A repository has screens when the `design` capability is on, the stack
   is `react-vite`, or its `package.json` declares `react`, `next`, `vue` or `svelte`; `doctor` reads
   it the same way. With the `design` capability, on exit `0` or `1` the repository then has every
   ledger it has from birth, and the verification below runs that plugin's gate too. Without a
   stylesheet the plugin builds on, it says the repository has no design floor and lays nothing;
   its question `repo-declares` still waits, and `doctor` sets the plugin's checks aside there. It
   comes here because the components and browser checks the plugin reads arrive with the install
   commands.
   - When the plugin is available in this session (its `/design-assembly:` skills are listed), run
     its init skill, `/design-assembly:init`, on this repository in its form for no one there,
     `--starter` (its script `init.mjs --target <repo> --starter`): the call the plugin asks of a
     tool that has just laid the floor. It lays the ledgers from birth and puts every choice on the
     plugin's waiting list, its question `repo-declares` included: whether the repository declares
     the plugin for everyone who opens it. The plugin's init writes that entry of
     `.claude/settings.json` once the owner answered; this setup never writes it. Pass no other
     flag, and never answer its questions yourself. The exit code of its script, as the plugin's
     init reports it:
     - `0`: done. Nothing waits; on a floor, the ledgers from birth are laid.
     - `1`: not a failure. Answers wait on a person (`repo-declares` at least); on a floor, the
       ledgers from birth are laid. Go on.
     - `2`: a wrong call, or a file it would merge into that cannot be read. Say in one line what
       it printed on its error stream, then go on.
   - When it is not available, say in one line what is missing and how to get it:
     `/plugin marketplace add phanlemanh/design-assembly`, then
     `/plugin install design-assembly@design-assembly`. Then go on: `/repo-setup:doctor` names the
     missing ledgers later.
5. Run `next_commands.verify`. Formatting failures: `make format` and run again. Anything else: at
   most 2 fixes, then report exactly what fails.
6. Run `doctor.py`. Explain what the score does and does not measure.
7. For each decided layer with rejected options, add a record in `wiki/decisions/`. With "Hand it to
   Claude", write one record for the whole setup. A repo without a wiki (`claude-plugin`) keeps
   these records in `docs/decisions/`.
8. Set `status: applied`.
9. Write the tour using `references/tour.md`. Then translate the prose of `README.md` into
   `docs_language` when it is not English, the "Start here" line included; keep commands, paths,
   links and code blocks as they are.

Ask once before creating a GitHub repository or pushing for the first time, and before
`make eval`, which spends API credit.

## 7. Outside the repository

At level `team`, once the repository has a GitHub remote: the work outside the repository is
listed in `ops/outside.toml` and done with `tools/outside.py`. Skip this stage at `starter`, and
say in one line that the level has no such tool.

The tool reads the ledger from the default branch of the remote. While the setup is not merged
there, `status` lists every row as not merged and runs nothing: offer the setup commit and the
push first (the one question of step 8), then run this stage; or, when the user wants to wait,
say that the first session after the merge runs it.

1. Run `python3 tools/outside.py status` and say in plain words what the machine will apply.
   Follow `/repo-setup:github` for the GitHub part: the dry run of `tools/github_setup.py`, then
   one go-ahead for its `--apply`.
2. Run `python3 tools/outside.py apply`, then `status` again.
3. When the `delivery` layer is `manual`, write the recipes and rows for that platform following
   `references/outside.md`, recipes in a pull request of their own.
4. Give the user the `Yours` list once, with the one command to run in a terminal of their own:
   `python3 tools/outside.py secrets`. Never ask for a key in the conversation.
5. When they say it is done, run `status` a last time and say what is left, unknown rows included.

## 8. Finish

Offer one commit: `chore: set up repository (repo-setup <preset>/<level>)`. Then give a short
summary: score and what it means, the three daily commands, what is not done, where the tour is.

When design-assembly laid the ledgers in step 6, offer once to go on with it, now or later:
- Where the repository was set up with a brand colour (the `brand_primary` answer), offer its adopt
  skill, `/design-assembly:adopt`: it asks the person to confirm that colour and the other answers
  that wait. Its status says of such a repository that the guide is not for it.
- Otherwise offer its guide, `/design-assembly:new`: it asks the person, layer by layer, about what
  came from the floor.

Either answer is fine; never answer its questions for them.

## Rules

- Never overwrite or delete existing files; never `--force`.
- Never commit secrets; never put real values in `.env.example`.
- `apply.py` is the only way to create files from presets.
- Do not present options outside the presets as automated.
- Never turn on `github-agents` unless the user asked.
- Never change a choice the user stated without asking.
- Later changes to the architecture or AI tier are manual: `apply.py` only adds files.
