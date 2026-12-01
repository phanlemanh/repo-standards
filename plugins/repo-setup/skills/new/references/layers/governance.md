# Layer: governance

**Framing.** How much may agents do on this repo, and who decides what merges? People decide, machines check: do not add a person as a checker. Also: should the system offer tools to agents (MCP), and should agents work from GitHub issues?

**Depends on:** ai, quality. Say how those decisions constrain this layer.

**Only one sensible answer when:** level `starter` and no agents on GitHub: use the sample policy and say so. Then say it in one line and move on.

## Options

Offer two or three. Put anything the user already named on the list, even if you would not
recommend it. Say when each option would be wrong.

| Option | Why | Trade-off | Wrong when | Label |
|---|---|---|---|---|
| Local Claude Code only | Nothing runs on GitHub but CI; at level `team`, a `low` change, product code included, merges once the required checks pass | No agent picks up issues | The team wants agents on GitHub | `automated` |
| Add `github-agents` (level `team`) | Agents work from issues and open PRs | Needs the GitHub App, one secret and API spend. Not yet run against a real Claude session | No one will review the results | `automated` |
| Add `mcp` | Agents use the system through checked actions | Another surface to secure | Nothing outside needs the actions | `automated` |
| Name a proof check (`proof.check`) | A tool already proves each change in CI: it becomes required, and the reviewer agent is not run again | That check must report on every pull request; naming it is a change to `governance/autonomy.yaml`, a pull request of its own that a person decides | Nothing proves changes yet | `partial` |
| Custom tiers or approvers (a person merges product code: `default: medium`) | An existing team policy, or a team that wants a person on every merge | A change to `governance/` is a pull request of its own that a code owner decides (`.claude/skills/autonomy-change`) | The sample policy fits | `partial` |

Labels: `automated` (`apply.py` does it and it is verified), `partial` (the core is automated and
the manual steps are listed), `manual` (only recorded, with guidance; `doctor` does not score it).

**Recommendation when the user hands this to Claude:** local Claude Code only. Never turn on `github-agents` without being asked.

At level `team`, say once, in plain words, what the sample policy does: no person checks by
default, so product code merges once the required checks pass; the rules of the game
(`governance/`, the machine's settings) wait for the owner; `make autonomy` shows when a person is
called and the switch for each place, `default: medium` among them.

## Recording

Write the result to `layers.governance` in `setup-blueprint.yaml`: `status`, `source` (`user` or
`proposed`), `automation`, `choice`, `why`, `rejected`, `manual_steps`. A layer marked `manual` is
not applied at all, so when a layer mixes both, use `partial`: keep what `apply.py` can do in `choice`
and put the rest in `manual_steps`.
Choice keys: `capabilities` (list), `marketplace`.
