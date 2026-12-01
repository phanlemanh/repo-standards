## What and why

<!-- One or two sentences. Link the intent: Closes #123 -->

## Spec

<!-- wiki/specs/NNNN-title.md, or "none (trivial change)" -->

## How it was verified

<!-- Tests added/changed, acceptance criteria covered, manual checks -->

## Human decisions needed

<!-- Anything the author (human or agent) could not decide alone. "None" if none. -->

## Checklist

- [ ] `make check` passes locally
- [ ] Tests added or updated for behaviour changes (acceptance criteria → tests)
- [ ] `ontology/` updated if business concepts, actions or rules changed (and called out here)
- [ ] `wiki/` updated (log line; decision / incident / entity page if relevant)
- [ ] No secrets, credentials or personal data in the diff

<!-- The autonomy gate labels this PR risk:low / risk:medium / risk:high.
     low: needs no approval; auto-merge merges it once the required checks pass. medium: a
     person merges, and the gate keeps auto-merge off.
     high: it changes the rules of the game, a code owner decides. -->
