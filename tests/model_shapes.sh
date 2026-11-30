# 62. A model written in a shape the tools do not expect gets a message, not a traceback.
#     Two faults the review of section 61 and of section 60 found, both older than those sections:
#     an action whose `entity` is a list stopped the model check, and an enum with no list of
#     values stopped the code generator after the check had said what was wrong.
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

echo "ok  a model in an unexpected shape gets a message (or misses reported above)"
