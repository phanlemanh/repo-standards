# 60. Two keys of an action the model check now reads in full
#     (docs/superpowers/specs/2026-11-30-record-states-and-planned-actions-design.md, 2.1 and 2.2).
#     `status: planned` marks an action that is declared and has no code: it answers the questions
#     of an entity and of a relation as a `later` line does, still makes its entity answer for its
#     properties, and stays out of the table of actions the generated code runs from.
#     `scope: {<role>: own | all}` is another way to write `roles` with `own`.
#     Sourced by tests/run.sh after tests/ontology_split.sh; uses its ROOT, S, TMP, json, miss and
#     the helpers of 51l (mk_errs, mk_sub) and 58 (dm_new).

ps_base="$TMP/planned-scope-base"
dm_new "$ps_base" --preset react-vite --level starter --with design >/dev/null
ps_new() { rm -rf "$1" && cp -R "$ps_base" "$1"; }
ps_warns() { ( cd "$1" && { python3 tools/wiki_lint.py --json || true; } ) | json '"\n".join(w["message"] for w in d["warnings"])' 2>/dev/null || echo "tools/wiki_lint.py gave no answer: it stopped before it could report"; }
ps_gen() { ( cd "$1" && python3 tools/ontology_codegen.py --lang "$2" --out "$TMP/ps-gen.$2" >/dev/null 2>&1 && cat "$TMP/ps-gen.$2" ) || true; }
# ps_has / ps_lacks <what went wrong> <text> <words>: the text is shown cut, since it may be a whole file
ps_has() { case "$2" in *"$3"*) ;; *) miss "planned and scope: $1: \"$3\" is not in: ${2:0:300}" ;; esac; }
ps_lacks() { case "$2" in *"$3"*) miss "planned and scope: $1: \"$3\" is in: ${2:0:300}" ;; esac; }

# 60a. a planned action answers as a `later` line does: not red, and listed on every run
ps="$TMP/planned-scope"; ps_new "$ps"
cat > "$ps/ontology/entities/Note.yaml" <<'EOF'
name: Note
description: A note on an item.
properties:
  id: { type: string, required: true }
  text: { type: string, required: true }
not_set:
  system: [id]
EOF
cat > "$ps/ontology/relations.yaml" <<'EOF'
relations:
  - from: Item
    name: has
    to: Note
    cardinality: many-to-many
EOF
cat >> "$ps/ontology/actions.yaml" <<'EOF'
  - name: createNote
    description: Add a note.
    entity: Note
    kind: create
    status: planned
    input:
      text: { type: string, required: true }
    relations: { has: [attach, detach] }
    roles: [staff]
  - name: listNotes
    description: List the notes.
    entity: Note
    kind: query
    status: planned
    output: Note[]
    roles: [staff]
  - name: renameItem
    description: Rename an item.
    entity: Item
    kind: update
    status: planned
    sets: [name]
    roles: [staff]
  - name: showItem
    description: Show one item.
    entity: Item
    kind: query
    status: live
    output: Item
    roles: [staff]
  - name: searchItems
    description: Search the items.
    entity: Item
    kind: query
    status: planned
    output: Item[]
    roles: [staff]
EOF
ps_e=$(mk_errs "$ps") || true
ps_w=$(ps_warns "$ps") || true
ps_lacks "a planned create and query are refused as missing" "$ps_e" "no 'create' action for Note"
ps_lacks "a planned create and query are refused as missing" "$ps_e" "no 'query' action for Note"
ps_lacks "a planned action is refused on the relation" "$ps_e" "no answer for"
ps_lacks "status: live is refused" "$ps_e" "status must be"
ps_has "what no action answers is still red" "$ps_e" "no 'update' action for Note"
ps_has "what no action answers is still red" "$ps_e" "no 'delete' action for Note"
ps_has "a planned action is not listed" "$ps_w" "Note: 'create' is planned, not built (action createNote has status: planned)"
ps_has "a planned action is not listed" "$ps_w" "Note: 'query' is planned, not built (action listNotes has status: planned)"
ps_has "a planned action on a relation is not listed" "$ps_w" "'attach' is planned, not built (action createNote has status: planned)"
# The sample Item carries `lifecycle: update: {later: ...}`. That line is not out of date while the
# action that would do it, renameItem, is only planned: the line is still what is listed.
ps_has "the later line of the sample is gone, so the next check proves nothing" "$ps_w" "Item: 'update' is planned, not built (Sample domain"
ps_lacks "a planned action makes the later line stale" "$ps_w" "lifecycle.update is out of date"
# An operation a live action does is done: a planned action beside it adds nothing to the list.
ps_lacks "a planned action is listed though a live one answers" "$ps_w" "Item: 'query' is planned"

# 60b. a planned action still makes its entity answer for its properties
ps_props="$TMP/planned-scope-props"; rm -rf "$ps_props" && cp -R "$ps" "$ps_props"
mk_sub "$ps_props/ontology/actions.yaml" $'    input:\n      text: { type: string, required: true }\n    relations' $'    relations'
ps_has "an entity only a planned action writes is not asked for its properties" "$(mk_errs "$ps_props" || true)" "Note: no create or update action sets text"

# 60c. a status that is neither live nor planned is red
ps_bad="$TMP/planned-scope-bad"; rm -rf "$ps_bad" && cp -R "$ps" "$ps_bad"
mk_sub "$ps_bad/ontology/actions.yaml" $'    status: live\n' $'    status: someday\n'
ps_has "an unknown status is not refused" "$(mk_errs "$ps_bad" || true)" "action 'showItem': status must be one of: live, planned"

# 60d. the generated code: a planned action is not in the table the code runs from, has no handler
#      and no input type, and its name is in a list of its own. Without one, the code is as before.
ps_ts=$(ps_gen "$ps" ts); ps_py=$(ps_gen "$ps" python)
[ -n "$ps_ts" ] && [ -n "$ps_py" ] || miss "planned and scope: no code is generated from a model with planned actions"
ps_has "the planned actions are not named in the TypeScript" "$ps_ts" 'export const PLANNED_ACTIONS: readonly string[] = ["createNote", "listNotes", "renameItem", "searchItems"];'
ps_has "the planned actions are not named in the Python" "$ps_py" 'PLANNED_ACTIONS: tuple[str, ...] = ("createNote", "listNotes", "renameItem", "searchItems")'
for ps_word in 'name: "createNote"' 'createNote(input' 'CreateNoteInput' 'name: "renameItem"'; do
  ps_lacks "a planned action is in the TypeScript the code runs from" "$ps_ts" "$ps_word"
done
for ps_word in 'name="createNote"' 'def create_note(' 'CreateNoteInput' 'name="renameItem"'; do
  ps_lacks "a planned action is in the Python the code runs from" "$ps_py" "$ps_word"
done
ps_has "a live action left the TypeScript" "$ps_ts" 'name: "showItem"'
ps_has "a live action left the Python" "$ps_py" 'name="showItem"'
ps_lacks "a model with no planned action gets the new list" "$(ps_gen "$ps_base" ts)" "PLANNED_ACTIONS"
ps_lacks "a model with no planned action gets the new list" "$(ps_gen "$ps_base" python)" "PLANNED_ACTIONS"

# 60e. scope is read in full: its keys are the roles that may run the action
ps_scope="$TMP/planned-scope-scope"; ps_new "$ps_scope"
cat >> "$ps_scope/ontology/roles.yaml" <<'EOF'
  - { name: lead, inherits: [staff], description: Leads a team }
EOF
cat >> "$ps_scope/ontology/actions.yaml" <<'EOF'
  - name: archiveItem
    description: Archive an item.
    entity: Item
    kind: command
    scope: { staff: all, lead: company }
EOF
ps_e=$(mk_errs "$ps_scope") || true
[ -z "$ps_e" ] || miss "planned and scope: an action that gives its roles as a scope (all, and company read as all) is refused: $ps_e"
ps_lacks "an action with a scope is told it has no roles" "$(ps_warns "$ps_scope" || true)" "action 'archiveItem': no roles"
ps_ts=$(ps_gen "$ps_scope" ts); ps_py=$(ps_gen "$ps_scope" python)
ps_has "the generated TypeScript does not take the roles from the scope" "$(awk '/name: "archiveItem"/{f=1} f' <<<"$ps_ts")" 'roles: ["staff", "lead"],'
ps_has "the generated Python does not take the roles from the scope" "$(awk '/name="archiveItem"/{f=1} f' <<<"$ps_py")" 'roles=("staff", "lead"),'

ps_red() { # <what> <message the check gives> <old> <new>: one change to the scope line, and it is red
  rm -rf "$ps_scope.red" && cp -R "$ps_scope" "$ps_scope.red"
  mk_sub "$ps_scope.red/ontology/actions.yaml" "$3" "$4"
  ps_has "$1 is not refused" "$(mk_errs "$ps_scope.red" || true)" "$2"
}
ps_line='    scope: { staff: all, lead: company }'
ps_red "a scope that names a role the model does not have" "action 'archiveItem': scope names role 'nobody', which is not in ontology/roles.yaml" "$ps_line" '    scope: { staff: all, nobody: company }'
ps_red "a scope of an unknown width" "action 'archiveItem': scope.staff must be own or all" "$ps_line" '    scope: { staff: wide, lead: company }'
ps_red "an action that writes both roles and scope" "action 'archiveItem': writes both roles and scope: keep one" "$ps_line" "$ps_line"$'\n    roles: [staff]'
ps_red "a scope that is not a mapping" "action 'archiveItem': scope must be a mapping of role -> own or all" "$ps_line" '    scope: [staff, lead]'
ps_red "an empty scope" "action 'archiveItem': scope must be a mapping of role -> own or all" "$ps_line" '    scope: {}'
ps_red "an action that writes both own and scope" "action 'archiveItem': writes both own and scope: keep one" "$ps_line" "$ps_line"$'\n    own: [staff]'
# The rules of `roles` hold for a role a scope names: a role that holds only its own needs a
# relation that says what "own" means, and agents that are forbidden are not given the action.
ps_red "a scope with own and no relation marked own" "staff may run it only on their own Item" "$ps_line" '    scope: { staff: own, lead: all }'
# With a relation that says what "own" means, a scope with own passes.
rm -rf "$ps_scope.own" && cp -R "$ps_scope" "$ps_scope.own"
mk_sub "$ps_scope.own/ontology/actions.yaml" "$ps_line" '    scope: { staff: own, lead: all }'
cat > "$ps_scope.own/ontology/relations.yaml" <<'EOF'
relations:
  - from: Item
    name: keeps
    to: Item
    own: true
    lifecycle: { via: Item }
EOF
ps_e=$(mk_errs "$ps_scope.own") || true
[ -z "$ps_e" ] || miss "planned and scope: a scope with own, and a relation marked own, is refused: $ps_e"
# `roles` written as a mapping gives its keys, as before this change: not a role made of the mapping.
rm -rf "$ps_scope.map" && cp -R "$ps_scope" "$ps_scope.map"
mk_sub "$ps_scope.map/ontology/actions.yaml" "$ps_line" '    roles: { staff: x, lead: y }'
ps_has "roles written as a mapping do not give its keys" "$(awk '/name: "archiveItem"/{f=1} f' <<<"$(ps_gen "$ps_scope.map" ts)")" 'roles: ["staff", "lead"],'
cat >> "$ps_scope/ontology/roles.yaml" <<'EOF'
  - { name: agent, description: AI agents }
EOF
ps_red "a scope that names agents while agents are forbidden" "action 'archiveItem': lists role 'agent' but agents are forbidden" "$ps_line" '    scope: { staff: all, agent: all }'

# 60f. the HTTP contract of a service follows the table the code runs from: a planned action has
#      no path, and the roles of a path come from the scope
ps_api="$TMP/planned-scope-api"
dm_new "$ps_api" --preset ts-api --archetype service-api --level starter >/dev/null
cat > "$ps_api/ontology/entities/Item.yaml" <<'EOF'
name: Item
description: A thing the service keeps.
properties:
  id: { type: string, required: true }
EOF
cat > "$ps_api/ontology/roles.yaml" <<'EOF'
roles:
  - { name: staff, description: People who use the service }
EOF
cat > "$ps_api/ontology/actions.yaml" <<'EOF'
actions:
  - name: listItems
    description: List the items.
    entity: Item
    kind: query
    output: Item[]
    scope: { staff: all }
  - name: createItem
    description: Add an item.
    entity: Item
    kind: create
    status: planned
    roles: [staff]
EOF
ps_paths=$( cd "$ps_api" && python3 tools/openapi_gen.py >/dev/null 2>&1 && json '" ".join(p + "=" + ",".join(v["post"]["x-roles"]) for p, v in sorted(d["paths"].items()) if "post" in v)' < contracts/openapi.json ) || true
[ "$ps_paths" = "/v1/actions/listItems=staff" ] || miss "planned and scope: the HTTP contract should have one action, listItems for staff, and has: $ps_paths"

# 60g. the autonomy card counts the actions an agent can run: those the generated code runs from.
#      A planned action has no code, so it is neither an action an agent confirms nor one it may not
#      run. The model of 60a has four live actions and four planned ones, all with agent unset.
ps_card() { python3 "$1/tools/autonomy_card.py" --root "$1" --json | json '"\n".join(r["when"] for r in d["called"]) + "\n" + "\n".join(i["what"] for i in d.get("not_allowed", []))'; }
ps_c=$(ps_card "$ps") || ps_c="the card gave no answer"
ps_has "the card counts planned actions as actions an agent may not run" "$ps_c" "run 4 product actions: agent is forbidden (or not set)"
rm -rf "$ps.card" && cp -R "$ps" "$ps.card"
mk_sub "$ps.card/ontology/actions.yaml" $'    status: live\n' $'    status: live\n    agent: confirm\n'
mk_sub "$ps.card/ontology/actions.yaml" $'    kind: update\n    status: planned\n' $'    kind: update\n    status: planned\n    agent: confirm\n'
ps_c=$(ps_card "$ps.card") || ps_c="the card gave no answer"
ps_has "the card counts a planned action as one an agent confirms" "$ps_c" "An agent runs one of 1 product actions marked confirm"
ps_has "the card counts planned actions as actions an agent may not run" "$ps_c" "run 3 product actions: agent is forbidden (or not set)"

echo "ok  planned actions and scope read in full (or misses reported above)"
