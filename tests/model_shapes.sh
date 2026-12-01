# 62. A model written in a shape the tools do not expect gets a message, not a traceback.
#     Two faults the review of section 61 and of section 60 found, both older than those sections:
#     an action whose `entity` is a list stopped the model check, and an enum with no list of
#     values stopped the code generator after the check had said what was wrong.
#     62d is the rest of that family: no model the check refuses ends either tool in a traceback.
#     The generator still writes code from such a model when it can (62b); when it cannot, it
#     says what the check says and writes nothing.
#     Sourced by tests/run.sh after tests/record_states.sh; uses its ROOT, S, TMP, json, miss, the
#     helpers of 51l (mk_errs, mk_sub) and of 60 (ps_base).

ms_has() { case "$2" in *"$3"*) ;; *) miss "model shapes: $1: \"$3\" is not in: ${2:0:400}" ;; esac; }
ms_lacks() { case "$2" in *"$3"*) miss "model shapes: $1: \"$3\" is in: ${2:0:400}" ;; esac; }
# ms_gen <repo> ts|python: what the generator says (both streams) and how it ends; the code is
# left in $TMP/ms-gen.<lang>
ms_gen() { ( cd "$1" && rm -f "$TMP/ms-gen.$2" && python3 tools/ontology_codegen.py --lang "$2" --out "$TMP/ms-gen.$2" 2>&1; echo "exit=$?" ) || true; }

# 62a. an action whose entity is a list: the check says so, and goes on to the rest of the model
ms="$TMP/model-shapes"; rm -rf "$ms" && cp -R "$ps_base" "$ms"
cat >> "$ms/ontology/actions.yaml" <<'EOF'
  - name: mergeItems
    description: Merge two items into one.
    entity: [Item, Item]
    kind: command
    roles: [nobody]
EOF
ms_e=$(mk_errs "$ms") || true
ms_lacks "the check stops on an action whose entity is a list" "$ms_e" "gave no answer"
ms_has "an action whose entity is a list is not refused" "$ms_e" "action 'mergeItems': entity must be the name of one entity"
ms_has "the check does not go on after an entity that is a list" "$ms_e" "action 'mergeItems': role 'nobody' is not in ontology/roles.yaml"

# 62b. an enum input with no list of values: the check says so, and the generator ends without a
#      traceback; the field is a plain string in the code it writes
ms_enum() { # <the spec of the input field `tag`>: the sample model with one more action
  rm -rf "$ms.enum" && cp -R "$ps_base" "$ms.enum"
  cat >> "$ms.enum/ontology/actions.yaml" <<EOF
  - name: tagItem
    description: Tag an item.
    entity: Item
    kind: command
    input:
      tag: $1
    roles: [staff]
EOF
}
for ms_spec in '{ type: enum }' '{ type: enum, values: 3 }' '{ type: enum, values: [] }'; do
  ms_enum "$ms_spec"
  ms_has "an enum input written $ms_spec is not refused" "$(mk_errs "$ms.enum" || true)" "action 'tagItem': input 'tag' enum needs values"
  for ms_lang in ts python; do
    ms_out=$(ms_gen "$ms.enum" "$ms_lang")
    ms_lacks "the $ms_lang generator stops on an enum input written $ms_spec" "$ms_out" "Traceback"
    ms_has "the $ms_lang generator does not end well on an enum input written $ms_spec" "$ms_out" "exit=0"
  done
  ms_has "an enum input with no values is not a plain string in the TypeScript" "$(cat "$TMP/ms-gen.ts" 2>/dev/null || true)" "  tag?: string;"
  ms_has "an enum input with no values is not a plain string in the Python" "$(cat "$TMP/ms-gen.python" 2>/dev/null || true)" "    tag: str | None = None"
done
# An enum input that has its values is written as before.
ms_enum '{ type: enum, values: [new, old] }'
[ -z "$(mk_errs "$ms.enum" || true)" ] || miss "model shapes: an enum input with values is refused: $(mk_errs "$ms.enum" || true)"
ms_gen "$ms.enum" ts >/dev/null; ms_gen "$ms.enum" python >/dev/null
ms_has "an enum input with values lost them in the TypeScript" "$(cat "$TMP/ms-gen.ts" 2>/dev/null || true)" '  tag?: "new" | "old";'
ms_has "an enum input with values lost them in the Python" "$(cat "$TMP/ms-gen.python" 2>/dev/null || true)" '    tag: Literal["new", "old"] | None = None'

# 62c. the same for a property of an entity: values that are not a list
rm -rf "$ms.prop" && cp -R "$ps_base" "$ms.prop"
mk_sub "$ms.prop/ontology/entities/Item.yaml" 'values: [active, pending, overdue]' 'values: 3'
ms_has "an enum property whose values are not a list is not refused" "$(mk_errs "$ms.prop" || true)" "property 'status': enum needs values: [...]"
for ms_lang in ts python; do
  ms_out=$(ms_gen "$ms.prop" "$ms_lang")
  ms_lacks "the $ms_lang generator stops on an enum property whose values are not a list" "$ms_out" "Traceback"
  ms_has "the $ms_lang generator does not end well on an enum property whose values are not a list" "$ms_out" "exit=0"
done

# 62d. the rest of the family: each shape below stopped the check, the generator or both
# ms_shape <what> <repo> <words of the check's message>: the check says so without stopping; the
# generator writes code, or refuses with the check's words and writes nothing
ms_shape() {
  ms_e=$(mk_errs "$2") || true
  ms_lacks "$1: the check stops" "$ms_e" "gave no answer"
  ms_has "$1: the check does not refuse it" "$ms_e" "$3"
  for ms_lang in ts python; do
    ms_out=$(ms_gen "$2" "$ms_lang")
    ms_lacks "$1: the $ms_lang generator stops" "$ms_out" "Traceback"
    case "$ms_out" in
      *exit=0) ;;
      *exit=1) ms_has "$1: the $ms_lang generator refuses without saying why" "$ms_out" "$3"
        [ ! -e "$TMP/ms-gen.$ms_lang" ] || miss "model shapes: $1: the $ms_lang generator refused and still wrote code" ;;
      *) miss "model shapes: $1: the $ms_lang generator ends in neither of two ways: ${ms_out:0:300}" ;;
    esac
  done
}
# ms_num <what> <repo> <words>: a name written as a number is a number only to PyYAML; the reader of
# tools/repo_ontology.py without it reads `3:` as the text "3", a name like any. Neither stops a tool.
ms_num() {
  if [ "$(cd "$2/tools" && python3 -B -c 'import repo_ontology as r; print(type(next(iter(r.parse_yaml("3: x")))).__name__)')" = int ]; then
    ms_shape "$@"
    return
  fi
  ms_lacks "$1 (read as text): the check stops" "$(mk_errs "$2")" "gave no answer"
  for ms_lang in ts python; do ms_lacks "$1 (read as text): the $ms_lang generator stops" "$(ms_gen "$2" "$ms_lang")" "Traceback"; done
}
ms_act() { # <name> <the keys of one more action, after its entity>: the sample model with it
  rm -rf "$ms.$1" && cp -R "$ps_base" "$ms.$1"
  printf '  - name: tagItem\n    description: Tag an item.\n    entity: Item\n%s' "$2" >> "$ms.$1/ontology/actions.yaml"
}
ms_ent() { # <name> <old> <new>: the sample model with one replacement in Item.yaml
  rm -rf "$ms.$1" && cp -R "$ps_base" "$ms.$1"
  mk_sub "$ms.$1/ontology/entities/Item.yaml" "$2" "$3"
}
ms_file() { # <name> <file under ontology/> <its text>: the sample model with that file
  rm -rf "$ms.$1" && cp -R "$ps_base" "$ms.$1"
  printf '%s' "$3" > "$ms.$1/ontology/$2"
}
ms_act in-str $'    kind: command\n    input:\n      tag: string\n    roles: [staff]\n'
ms_shape "an input field written as a word" "$ms.in-str" "action 'tagItem': input 'tag' needs a valid type"
ms_act in-list $'    kind: command\n    input: [tag]\n    roles: [staff]\n'
ms_shape "an input that is a list" "$ms.in-list" "action 'tagItem': input must be a mapping of field -> {type: ...}"
ms_act in-word $'    kind: command\n    input: tag\n    roles: [staff]\n'
ms_shape "an input that is a word" "$ms.in-word" "action 'tagItem': input must be a mapping of field -> {type: ...}"
ms_act in-num $'    kind: command\n    input:\n      3: { type: string }\n    roles: [staff]\n'
ms_num "an input field named by a number" "$ms.in-num" "action 'tagItem': input field names must be text"
ms_act roles-num $'    kind: command\n    roles: 3\n'
ms_shape "roles written as a number" "$ms.roles-num" "action 'tagItem': role '3' is not in ontology/roles.yaml"
ms_act kind-list $'    kind: [command]\n    roles: [staff]\n'
ms_shape "a kind that is a list" "$ms.kind-list" "action 'tagItem': kind must be one of"
ms_act agent-list $'    kind: command\n    agent: [allowed]\n    roles: [staff]\n'
ms_shape "an agent mode that is a list" "$ms.agent-list" "action 'tagItem': agent must be one of"
rm -rf "$ms.no-name" && cp -R "$ps_base" "$ms.no-name"
printf '  - description: No name.\n    entity: Item\n    kind: command\n    roles: [staff]\n' >> "$ms.no-name/ontology/actions.yaml"
ms_shape "an action with no name" "$ms.no-name" "action '': name must be camelCase"
ms_file actions-num actions.yaml $'actions: 3\n'
ms_shape "actions written as a number" "$ms.actions-num" "actions must be a list"
ms_file actions-map actions.yaml $'actions: { tagItem: 1 }\n'
ms_shape "actions written as a mapping" "$ms.actions-map" "actions must be a list"
ms_file role-no-name roles.yaml $'roles:\n  - { description: People who use the product }\n'
ms_shape "a role with no name" "$ms.role-no-name" "each role needs a name"
ms_file relations-num relations.yaml $'relations: 3\n'
ms_shape "relations written as a number" "$ms.relations-num" "relations must be a list"
ms_ent props-num $'properties:\n  id: { type: integer, required: true }\n  name: { type: string, required: true }\n  status: { type: enum, values: [active, pending, overdue], required: true }\n  date: { type: date, required: true }\n  total: { type: number, required: true }\n' $'properties: 3\n'
ms_shape "properties written as a number" "$ms.props-num" "properties must be a mapping of name -> {type: ...}"
ms_ent prop-num $'properties:\n' $'properties:\n  3: { type: string }\n'
ms_num "a property named by a number" "$ms.prop-num" "property names must be text"
ms_ent type-list $'properties:\n' $'properties:\n  extra: { type: [string] }\n'
ms_shape "a property type that is a list" "$ms.type-list" "property 'extra': unknown type"
ms_ent subs-list $'properties:\n' $'subtypes: [Big]\nproperties:\n'
ms_shape "subtypes written as a list" "$ms.subs-list" "subtypes must be a mapping of name -> {description: ..., rule: ...}"
ms_ent bad-yaml 'description: A record' 'description: [A record]'
ms_shape "an entity file that is not YAML" "$ms.bad-yaml" "invalid YAML"
ms_file actions-yaml actions.yaml $'actions: [\n'
ms_shape "an actions file that is not YAML" "$ms.actions-yaml" "invalid YAML"
ms_file relations-yaml relations.yaml $'relations: [\n'
ms_shape "a relations file that is not YAML" "$ms.relations-yaml" "invalid YAML"
ms_file inherits-num roles.yaml $'roles:\n  - { name: staff, inherits: 3 }\n'
ms_shape "inherits written as a number" "$ms.inherits-num" "role 'staff': inherits must be a list of role names"
ms_act target-list $'    kind: command\n    input:\n      tag: { type: ref, target: [Item] }\n    roles: [staff]\n'
ms_shape "an input ref target that is a list" "$ms.target-list" "action 'tagItem': input 'tag' ref target"
ms_ent prop-target-list $'properties:\n' $'properties:\n  extra: { type: ref, target: [Item] }\n'
ms_shape "a property ref target that is a list" "$ms.prop-target-list" "property 'extra': ref target"
ms_file rel-from-list relations.yaml $'relations:\n  - { from: [Item], name: has, to: Item }\n'
ms_shape "a relation end that is a list" "$ms.rel-from-list" "is not an entity"
ms_file rel-card-list relations.yaml $'relations:\n  - { from: Item, name: has, to: Item, cardinality: [one-to-many] }\n'
ms_shape "a cardinality that is a list" "$ms.rel-card-list" "unknown cardinality"
ms_ent rules-num $'properties:\n' $'rules: 3\nproperties:\n'
ms_shape "rules written as a number" "$ms.rules-num" "rules must be a list"
# A subtype written as a word is a warning, not an error: the model is accepted, so code is written.
ms_ent sub-word $'properties:\n' $'subtypes:\n  Big: x\nproperties:\n'
[ -z "$(mk_errs "$ms.sub-word" || true)" ] || miss "model shapes: a subtype written as a word is refused: $(mk_errs "$ms.sub-word" || true)"
for ms_lang in ts python; do
  ms_has "the $ms_lang generator writes no code for a subtype written as a word" "$(ms_gen "$ms.sub-word" "$ms_lang")" "exit=0"
done
# The generator asks the check only once it has stopped: a tools/wiki_lint.py that does not load
# (conflict markers left by an upgrade, a repository's own copy that is broken) does not stop it on
# a model it can read.
rm -rf "$ms.lint-broken" && cp -R "$ps_base" "$ms.lint-broken"
printf '<<<<<<< this repository\n' >> "$ms.lint-broken/tools/wiki_lint.py"
for ms_lang in ts python; do
  ms_has "the $ms_lang generator needs a tools/wiki_lint.py that loads to write code from a sound model" "$(ms_gen "$ms.lint-broken" "$ms_lang")" "exit=0"
done
# What the generator writes from a model the check accepts is not hidden: a fault in the generator
# itself still ends in its traceback, and does not read as a fault of the model.
rm -rf "$ms.fault" && cp -R "$ps_base" "$ms.fault"
mk_sub "$ms.fault/tools/ontology_codegen.py" $'    entities = load_entities(root)\n' $'    entities = load_entities(root)\n    raise RuntimeError("a fault in the generator")\n'
ms_out=$(ms_gen "$ms.fault" ts)
ms_has "a fault in the generator is hidden on a model the check accepts" "$ms_out" "RuntimeError: a fault in the generator"
ms_lacks "a fault in the generator reads as a fault of the model" "$ms_out" "ontology/ has errors"

# 62e. an item that is not a mapping is not dropped in silence. A table of actions written as a
#      list of names was read as no actions at all, which turned off every check that waits for one
#      (the four answers of an entity, the relations, the properties, the states) and left the
#      model green; roles written as a list of names were read as no roles, so no role an action
#      names was checked.
ms_file roles-words roles.yaml $'roles:\n  - staff\n'
ms_shape "roles written as a list of names" "$ms.roles-words" "each role must be a mapping, not 'staff'"
ms_file actions-words actions.yaml $'actions:\n  - listItems\n  - createItem\n'
ms_shape "actions written as a list of names" "$ms.actions-words" "each action must be a mapping, not 'listItems'"
ms_has "the second name among the actions is not refused" "$(mk_errs "$ms.actions-words" || true)" "each action must be a mapping, not 'createItem'"
# One name among the actions: it is refused, and the actions beside it are still read.
ms_act word-among $'    kind: command\n    roles: [nobody]\n  - loose\n'
ms_shape "a name among the actions" "$ms.word-among" "each action must be a mapping, not 'loose'"
ms_has "the actions beside a name are not read" "$(mk_errs "$ms.word-among" || true)" "action 'tagItem': role 'nobody' is not in ontology/roles.yaml"
ms_file relations-words relations.yaml $'relations:\n  - keeps\n'
ms_shape "relations written as a list of names" "$ms.relations-words" "each relation must be a mapping"
# The sample model, where every item is a mapping, is said nothing new.
ms_lacks "a model whose items are mappings is told they are not" "$(mk_errs "$ps_base" || true)" "must be a mapping"

echo "ok  a model in an unexpected shape gets a message (or misses reported above)"
