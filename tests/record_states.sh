# 61. The states of a record
#     (docs/superpowers/specs/2026-11-30-record-states-and-planned-actions-design.md, 2.3).
#     An entity that has states says so under `states:`: the enum property that holds the state,
#     the state of a new record, the states in which a record is a draft, and the moves, each made
#     by one action. An action says where it runs with `states: [...]`. Only an entity that
#     declares the block is asked anything.
#     Sourced by tests/run.sh after tests/planned_scope.sh; uses its ROOT, S, TMP, json, miss, the
#     helpers of 51l (mk_errs, mk_sub), of 58 (dm_new) and of 60 (ps_base, ps_warns, ps_gen).

rs_has() { case "$2" in *"$3"*) ;; *) miss "record states: $1: \"$3\" is not in: ${2:0:400}" ;; esac; }
rs_lacks() { case "$2" in *"$3"*) miss "record states: $1: \"$3\" is in: ${2:0:400}" ;; esac; }
rs_flat() { tr -s ' \n' ' ' <<<"$1"; } # generated code on one line, so a table can be matched whole

# 61a. a model with states passes, and the state property needs no line under not_set
rs="$TMP/record-states"; rm -rf "$rs" && cp -R "$ps_base" "$rs"
cat > "$rs/ontology/entities/Agreement.yaml" <<'EOF'
name: Agreement
description: An agreement with a customer.
properties:
  id: { type: string, required: true }
  title: { type: string, required: true }
  status: { type: enum, values: [draft, active, paused, ended], required: true }
states:
  property: status
  initial: draft
  draft: [draft]
  moves:
    - { from: draft, to: active, by: activateAgreement }
    - { from: active, to: paused, by: pauseAgreement }
    - { from: [active, paused], to: ended, by: endAgreement }
lifecycle:
  delete: { never: Kept for the accounts, decided_by: "Lan, 2026-01-05" }
not_set:
  system: [id]
EOF
cat >> "$rs/ontology/actions.yaml" <<'EOF'
  - name: createAgreement
    description: Draft an agreement.
    entity: Agreement
    kind: create
    input:
      title: { type: string, required: true }
    roles: [staff]
  - name: listAgreements
    description: List the agreements.
    entity: Agreement
    kind: query
    output: Agreement[]
    roles: [staff]
  - name: renameAgreement
    description: Rename an agreement that has not ended.
    entity: Agreement
    kind: update
    sets: [title]
    states: [draft, active, paused]
    roles: [staff]
  - name: activateAgreement
    description: Put a draft into force.
    entity: Agreement
    kind: command
    states: [draft]
    roles: [staff]
  - name: pauseAgreement
    description: Pause an agreement in force.
    entity: Agreement
    kind: command
    roles: [staff]
  - name: endAgreement
    description: End an agreement.
    entity: Agreement
    kind: update
    sets: []
    states: [active, paused]
    roles: [staff]
EOF
rs_e=$(mk_errs "$rs") || true
[ -z "$rs_e" ] || miss "record states: a model with states, moves and actions that say where they run is refused: $rs_e"
rs_lacks "a model with states and no debt lists one" "$(ps_warns "$rs" || true)" "Agreement:"
# The sample model has no states block: nothing new is said about it.
rs_lacks "an entity with no states block is asked about states" "$(mk_errs "$ps_base" || true)$(ps_warns "$ps_base" || true)" "state"

rs_red() { # <what> <message the check gives> <file under ontology/> <old> <new>: one change, and it is red
  rm -rf "$rs.red" && cp -R "$rs" "$rs.red"
  mk_sub "$rs.red/ontology/$3" "$4" "$5"
  rs_has "$1 is not refused" "$(mk_errs "$rs.red" || true)" "$2"
}
rs_ent=entities/Agreement.yaml
rs_values="(draft, active, paused, ended)"

# 61b. rule 1: the state is held by an enum property of the entity
rs_red "states on a property that is not an enum" "states.property: 'title' is not an enum property of Agreement" $rs_ent 'property: status' 'property: title'
rs_red "states on a property the entity does not have" "states.property: 'phase' is not an enum property of Agreement" $rs_ent 'property: status' 'property: phase'
rs_red "states with no property" "states.property: name the enum property that holds the state" $rs_ent $'  property: status\n' ''

# 61c. rule 2: every state that is named is a value of that enum
rs_red "an initial state that is not a value" "states.initial: 'new' is not a value of status $rs_values" $rs_ent 'initial: draft' 'initial: new'
rs_red "states with no initial state" "states.initial: say the state of a record that was just created" $rs_ent $'  initial: draft\n' ''
rs_red "a draft state that is not a value" "states.draft: 'sketch' is not a value of status $rs_values" $rs_ent 'draft: [draft]' 'draft: [draft, sketch]'
rs_red "a move from a state that is not a value" "states.moves: from 'frozen' is not a value of status $rs_values" $rs_ent 'from: [active, paused]' 'from: [active, frozen]'
rs_red "a move to a state that is not a value" "states.moves: to 'closed' is not a value of status $rs_values" $rs_ent 'to: ended' 'to: closed'
rs_red "an action that runs in a state that is not a value" "action 'renameAgreement': states names 'frozen', which is not a value of Agreement.status $rs_values" actions.yaml 'states: [draft, active, paused]' 'states: [draft, active, frozen]'
rs_red "an action whose states are not a list of names" "action 'renameAgreement': states must be a list of states of its entity" actions.yaml 'states: [draft, active, paused]' 'states: { draft: true }'
# An action can only name the states of an entity that declares them.
rs_red "an action that names states of an entity with none" "action 'listItems': states needs an entity that declares states (Item has no states block)" actions.yaml $'    kind: query\n    output: Item[]' $'    kind: query\n    states: [active]\n    output: Item[]'

rs_red "an action with states and no entity" "action 'pauseAgreement': states needs entity: the thing whose states it names" actions.yaml $'    entity: Agreement\n    kind: command\n    roles: [staff]\n' $'    kind: command\n    states: [active]\n    roles: [staff]\n'

# 61d. rule 3: a state no move reaches is red, unless the entity says why under not_reached
rs_none="no move reaches paused"
rs_red "a state no move reaches" "Agreement: $rs_none" $rs_ent '{ from: active, to: paused, by: pauseAgreement }' '{ from: active, to: ended, by: pauseAgreement }'
# A move from a state to itself brings no record to it.
rs_red "a state only a move from itself reaches" "Agreement: $rs_none" $rs_ent '{ from: active, to: paused, by: pauseAgreement }' '{ from: paused, to: paused, by: pauseAgreement }'
rs_nr() { # <lines to put under states, after the moves>: the model in which no move reaches paused
  rm -rf "$rs.nr" && cp -R "$rs" "$rs.nr"
  mk_sub "$rs.nr/ontology/$rs_ent" '{ from: active, to: paused, by: pauseAgreement }' '{ from: active, to: ended, by: pauseAgreement }'
  mk_sub "$rs.nr/ontology/$rs_ent" $'by: endAgreement }\n' $'by: endAgreement }\n'"$1"$'\n'
}
rs_nr $'  not_reached:\n    paused: { later: Roadmap row 21 }'
rs_e=$(mk_errs "$rs.nr") || true
[ -z "$rs_e" ] || miss "record states: a state no move reaches, recorded as later, is refused: $rs_e"
rs_has "a state recorded as later is not listed" "$(ps_warns "$rs.nr" || true)" "Agreement: state 'paused' is planned, not reached (Roadmap row 21)"
rs_nr $'  not_reached:\n    paused: { import: true }'
rs_e=$(mk_errs "$rs.nr") || true
[ -z "$rs_e" ] || miss "record states: a state only an import reaches is refused: $rs_e"
rs_lacks "a state only an import reaches is listed as a debt" "$(ps_warns "$rs.nr" || true)" "state 'paused'"
rs_nr $'  not_reached:\n    paused: { never: Not sold here, decided_by: "Lan, 2026-01-05" }'
rs_e=$(mk_errs "$rs.nr") || true
[ -z "$rs_e" ] || miss "record states: a state a person decided is never reached is refused: $rs_e"
rs_nr $'  not_reached:\n    paused: { never: Not sold here }'
rs_has "a never with nobody who decided is not refused" "$(mk_errs "$rs.nr" || true)" "states.not_reached.paused: 'never' needs decided_by"
rs_nr $'  not_reached:\n    paused: soon'
rs_has "a not_reached line that is not a choice is not refused" "$(mk_errs "$rs.nr" || true)" "states.not_reached.paused: give later: <where>, never: <reason> with decided_by, or import: true"
rs_nr $'  not_reached:\n    frozen: { import: true }'
rs_e=$(mk_errs "$rs.nr") || true
rs_has "a not_reached line for a state that is not a value is not refused" "$rs_e" "states.not_reached: 'frozen' is not a value of status $rs_values"
rs_has "a line for another state answers for paused" "$rs_e" "Agreement: $rs_none"
# A line for a state a move does reach is out of date, as a lifecycle line an action covers is.
rm -rf "$rs.stale" && cp -R "$rs" "$rs.stale"
mk_sub "$rs.stale/ontology/$rs_ent" $'by: endAgreement }\n' $'by: endAgreement }\n  not_reached:\n    paused: { later: Roadmap row 21 }\n'
rs_has "a not_reached line for a state a move reaches is not reported" "$(ps_warns "$rs.stale" || true)" "states.not_reached.paused is out of date: pauseAgreement moves a record to it, remove the entry"

# 61e. rule 4: a move is made by an update or command action of the entity
rs_red "a move made by no action" "states.moves: draft -> active: 'startAgreement' is not an action in ontology/actions.yaml" $rs_ent 'by: activateAgreement' 'by: startAgreement'
rs_red "a move made by a query" "states.moves: draft -> active: listAgreements (query, on Agreement) cannot make it: a move is made by an update or command action of Agreement" $rs_ent 'by: activateAgreement' 'by: listAgreements'
rs_red "a move made by an action of another entity" "states.moves: draft -> active: deleteItem (delete, on Item) cannot make it: a move is made by an update or command action of Agreement" $rs_ent 'by: activateAgreement' 'by: deleteItem'
rs_red "a move with no action" "states.moves: draft -> active: give from, to and by" $rs_ent '{ from: draft, to: active, by: activateAgreement }' '{ from: draft, to: active }'
rs_red "moves that are not a list" "states.moves must be a list of {from: <state or states>, to: <state>, by: <action>}" $rs_ent $'  moves:\n    - { from: draft, to: active, by: activateAgreement }\n    - { from: active, to: paused, by: pauseAgreement }\n    - { from: [active, paused], to: ended, by: endAgreement }\n' $'  moves: later\n'

# 61f. rule 5: an action that makes a move from a state runs in that state
rs_red "an action that makes a move from a state it does not run in" "action 'endAgreement': makes the move paused -> ended of Agreement, but its states do not list paused" actions.yaml 'states: [active, paused]' 'states: [active]'

# 61g. rule 6: an update does not write the state: a state changes only through a move
rs_six="sets status, the state of Agreement: a state changes only through a move"
rs_red "an update that sets the state property" "action 'renameAgreement': $rs_six" actions.yaml 'sets: [title]' 'sets: [title, status]'
rs_red "an update that takes the state property as input" "action 'endAgreement': $rs_six" actions.yaml $'    sets: []\n' $'    input:\n      status: { type: enum, values: [ended] }\n'

# 61h. the block itself
rs_red "states that are not a mapping" "states must be a mapping with property, initial and moves" $rs_ent $'states:\n  property: status\n  initial: draft\n  draft: [draft]\n  moves:\n    - { from: draft, to: active, by: activateAgreement }\n    - { from: active, to: paused, by: pauseAgreement }\n    - { from: [active, paused], to: ended, by: endAgreement }\n' $'states: [draft, active]\n'
rs_red "an unknown key under states" "states.final: unknown key (use one of: property, initial, draft, moves, not_reached)" $rs_ent $'  initial: draft\n' $'  initial: draft\n  final: ended\n'

# 61i. shapes a person may write. An enum whose values are not a list gets a message, not a
#      traceback; a state named by a number, or by a word YAML reads as false, is a name like any.
rs_red "a state property whose values are not a list" "states.property: 'status' has no list of values" $rs_ent 'values: [draft, active, paused, ended]' 'values: 3'
rm -rf "$rs.num" && cp -R "$rs" "$rs.num"
cat > "$rs.num/ontology/entities/Ticket.yaml" <<'EOF'
name: Ticket
description: A ticket under an agreement, with numbered steps.
properties:
  id: { type: string, required: true }
  step: { type: enum, values: [0, 1, 2], required: true }
  light: { type: enum, values: [off, on], required: true }
states:
  property: step
  initial: 0
  draft: [0]
  moves:
    - { from: 0, to: 1, by: advanceTicket }
    - { from: 1, to: 2, by: advanceTicket }
lifecycle: { via: Agreement }
EOF
cat >> "$rs.num/ontology/actions.yaml" <<'EOF'
  - name: advanceTicket
    description: Take a ticket one step on.
    entity: Ticket
    kind: command
    states: [0, 1]
    roles: [staff]
EOF
rs_e=$(mk_errs "$rs.num") || true
[ -z "$rs_e" ] || miss "record states: states named by numbers are refused: $rs_e"
rs_num=$(rs_flat "$(ps_gen "$rs.num" ts)")
rs_has "states named by numbers are lost in the generated code" "$rs_num" 'Ticket: { property: "step", initial: "0", draft: ["0"], moves: [ { from: ["0"], to: "1", by: "advanceTicket", },'
rs_has "an action that runs in numbered states loses them" "$rs_num" 'advanceTicket: ["0", "1"],'
# `off` is false to YAML: as a first state it is still a state, not a missing one.
mk_sub "$rs.num/ontology/entities/Ticket.yaml" $'  property: step\n  initial: 0\n  draft: [0]\n  moves:\n    - { from: 0, to: 1, by: advanceTicket }\n    - { from: 1, to: 2, by: advanceTicket }\n' $'  property: light\n  initial: off\n  moves:\n    - { from: off, to: on, by: advanceTicket }\n'
mk_sub "$rs.num/ontology/actions.yaml" 'states: [0, 1]' 'states: [off]'
rs_e=$(mk_errs "$rs.num") || true
[ -z "$rs_e" ] || miss "record states: a first state YAML reads as false is refused: $rs_e"

# 61j. a move a planned action makes is listed, not red, and the state it leads to is reached
rm -rf "$rs.plan" && cp -R "$rs" "$rs.plan"
mk_sub "$rs.plan/ontology/actions.yaml" $'    kind: command\n    roles: [staff]\n' $'    kind: command\n    status: planned\n    roles: [staff]\n'
rs_e=$(mk_errs "$rs.plan") || true
[ -z "$rs_e" ] || miss "record states: a move made by a planned action is refused: $rs_e"
rs_has "a move a planned action makes is not listed" "$(ps_warns "$rs.plan" || true)" "Agreement: the move active -> paused is planned, not built (action pauseAgreement has status: planned)"

# 61k. the generated code: for each entity with states its property, the first state, the draft
#      states and the moves; for each action the states it runs in; and a function that asks.
#      An action that makes moves and names no states runs where its moves start.
rs_ts=$(ps_gen "$rs" ts); rs_py=$(ps_gen "$rs" python)
[ -n "$rs_ts" ] && [ -n "$rs_py" ] || miss "record states: no code is generated from a model with states"
rs_ts1=$(rs_flat "$rs_ts"); rs_py1=$(rs_flat "$rs_py")
rs_has "the TypeScript lacks the states of the entity" "$rs_ts1" 'export const STATES: Readonly<Record<string, EntityStates>> = { Agreement: { property: "status", initial: "draft", draft: ["draft"], moves: [ { from: ["draft"], to: "active", by: "activateAgreement", },'
rs_has "the TypeScript lacks a move from two states" "$rs_ts1" '{ from: ["active", "paused"], to: "ended", by: "endAgreement", },'
rs_has "the TypeScript lacks the states each action runs in" "$rs_ts1" 'export const ACTION_STATES: Readonly<Record<string, readonly string[]>> = { renameAgreement: ["draft", "active", "paused"], activateAgreement: ["draft"], pauseAgreement: ["active"], endAgreement: ["active", "paused"], };'
rs_has "the TypeScript lacks the function that asks" "$rs_ts1" 'export function runsIn(action: string, state: string): boolean {'
rs_has "the Python lacks the states of the entity" "$rs_py1" 'STATES: dict[str, EntityStates] = { "Agreement": EntityStates( property="status", initial="draft", draft=("draft",), moves=( StateMove( source=("draft",), to="active", by="activateAgreement", ),'
rs_has "the Python lacks the states each action runs in" "$rs_py1" 'ACTION_STATES: dict[str, tuple[str, ...]] = { "renameAgreement": ("draft", "active", "paused"), "activateAgreement": ("draft",), "pauseAgreement": ("active",), "endAgreement": ("active", "paused"), }'
# The function, asked: the generated Python is run.
rs_run() { # <generated Python file>: what runs_in answers for six pairs of action and state
  python3 -B - "$1" <<'PY'
import importlib.machinery, importlib.util, sys
loader = importlib.machinery.SourceFileLoader("generated_states", sys.argv[1])
spec = importlib.util.spec_from_loader("generated_states", loader)
mod = importlib.util.module_from_spec(spec)
sys.modules["generated_states"] = mod
loader.exec_module(mod)
asked = [
    ("activateAgreement", "draft"), ("activateAgreement", "active"), ("pauseAgreement", "active"),
    ("pauseAgreement", "ended"), ("renameAgreement", "ended"), ("listAgreements", "ended"),
]
print(" ".join(f"{a}@{s}={'yes' if mod.runs_in(a, s) else 'no'}" for a, s in asked))
PY
}
rs_ask=$(rs_run "$TMP/ps-gen.python" 2>&1) || true
[ "$rs_ask" = "activateAgreement@draft=yes activateAgreement@active=no pauseAgreement@active=yes pauseAgreement@ended=no renameAgreement@ended=no listAgreements@ended=yes" ] || miss "record states: the generated function answers: $rs_ask"
# A model with no states block gets none of it: its generated code is what it was.
for rs_word in STATES EntityStates runsIn runs_in; do
  rs_lacks "a model with no states gets the new TypeScript" "$(ps_gen "$ps_base" ts)" "$rs_word"
  rs_lacks "a model with no states gets the new Python" "$(ps_gen "$ps_base" python)" "$rs_word"
done
# A move a planned action makes is not in the table the code runs from, as the action is not.
rs_ts=$(rs_flat "$(ps_gen "$rs.plan" ts)")
rs_lacks "a move a planned action makes is in the generated moves" "$rs_ts" 'by: "pauseAgreement"'
rs_lacks "a planned action is given states to run in" "$rs_ts" 'pauseAgreement: ['
rs_has "the other moves left the generated code" "$rs_ts" 'by: "endAgreement"'

# 61k. a states block that names no property gets one message, about the block. Which enum property
#      the moves set is not known until it names one, so no enum property is asked whether an action
#      sets it; a property that is not an enum still is, and so is every property once the block
#      names one, or when there is no block.
rs_block=$'states:\n  property: status\n  initial: draft\n  draft: [draft]\n  moves:\n    - { from: draft, to: active, by: activateAgreement }\n    - { from: active, to: paused, by: pauseAgreement }\n    - { from: [active, paused], to: ended, by: endAgreement }\n'
rs_unset="Agreement: no create or update action sets"
rs_one() { # <what> <the block written instead> <the message about the block>
  rm -rf "$rs.one" && cp -R "$rs" "$rs.one"
  mk_sub "$rs.one/ontology/$rs_ent" "$rs_block" "$2"
  rs_e=$(mk_errs "$rs.one") || true
  rs_has "$1: the block is not refused" "$rs_e" "$3"
  rs_lacks "$1: the state property is asked for as well" "$rs_e" "$rs_unset status"
}
rs_one "an empty states block" $'states:\n' "states must be a mapping with property, initial and moves"
rs_one "states: {}" $'states: {}\n' "states.property: name the enum property that holds the state"
rs_one "states: []" $'states: []\n' "states must be a mapping with property, initial and moves"
rs_one "a states block with no property" $'states:\n  initial: draft\n' "states.property: name the enum property that holds the state"
# What is missing for real is still said.
mk_sub "$rs.one/ontology/$rs_ent" $'  title: { type: string, required: true }\n' $'  title: { type: string, required: true }\n  note: { type: text }\n'
rs_has "a property that is not an enum is not asked for beside a block with no property" "$(mk_errs "$rs.one" || true)" "$rs_unset note"
rm -rf "$rs.one" && cp -R "$rs" "$rs.one"
mk_sub "$rs.one/ontology/$rs_ent" $'  title: { type: string, required: true }\n' $'  title: { type: string, required: true }\n  tier: { type: enum, values: [basic, gold] }\n'
rs_has "an enum property the states do not hold is not asked for" "$(mk_errs "$rs.one" || true)" "$rs_unset tier"
mk_sub "$rs.one/ontology/$rs_ent" $'  property: status\n' $'  property: phase\n'
rs_has "the state property is not asked for when the block names another one" "$(mk_errs "$rs.one" || true)" "$rs_unset tier, status"
mk_sub "$rs.one/ontology/$rs_ent" "${rs_block/property: status/property: phase}" ''
rs_has "the state property is not asked for when there is no block" "$(mk_errs "$rs.one" || true)" "$rs_unset tier, status"

echo "ok  the states of a record (or misses reported above)"
