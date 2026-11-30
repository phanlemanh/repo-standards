# 59. The model checks have a file of their own. tools/ontology_actions.py had grown past the size
#     limit every repository is given (800 lines a file), so the checks moved to
#     tools/ontology_checks.py. Nothing they say changed, and tools/wiki_lint.py still enters through
#     ontology_actions.lint, so keeping a repository's own copy of that file keeps its own checks
#     (docs/superpowers/specs/2026-11-30-record-states-and-planned-actions-design.md, section 7).
#     What an upgrade does to a copy the repository changed is the three-way merge of section 47.
#     Sourced by tests/run.sh after tests/design_model.sh; uses its ROOT, S, TMP, json, miss and the
#     helpers of 51l (mk_errs) and 58 (dm_new, dm_forget, dm_json).

# 59a. every tool the plugin lays in a repository keeps the limit it gives that repository
while IFS= read -r os_tool; do
  os_n=$(wc -l < "$os_tool" | tr -d ' ')
  [ "$os_n" -le 800 ] || miss "model checks: ${os_tool#"$ROOT"/} has $os_n lines, more than 800"
done < <(find "$ROOT/plugins/repo-setup/presets" "$ROOT/plugins/repo-setup/archetypes" \
  "$ROOT/plugins/repo-setup/capabilities" -path '*/tools/*' -name '*.py' | sort)

# 59b. a repository with a model has both files; a plugin marketplace, which has no model, has neither
os="$TMP/ontology-split"
dm_new "$os" --preset react-vite --level starter --with design >/dev/null
for os_file in tools/ontology_actions.py tools/ontology_checks.py; do
  [ -f "$os/$os_file" ] || miss "model checks: a new repository has no $os_file"
done
os_plugin="$TMP/ontology-split-plugin"
dm_new "$os_plugin" --preset claude-plugin --level starter >/dev/null
for os_file in tools/ontology_actions.py tools/ontology_checks.py; do
  [ ! -e "$os_plugin/$os_file" ] || miss "model checks: a plugin marketplace is given $os_file"
done

# 59c. each of the four checks still speaks through the one entry point: the table of actions, the
#      four answers of an entity, the relations, the properties
[ -z "$(mk_errs "$os")" ] || miss "model checks: the sample model fails its own check: $(mk_errs "$os")"
cat >> "$os/ontology/actions.yaml" <<'EOF'
  - name: BadName
    description: An action that breaks one rule of each check.
    entity: Item
    kind: command
    roles: [staff]
    relations: { nope: [attach] }
    sets: [nope]
EOF
cat > "$os/ontology/entities/Thing.yaml" <<'EOF'
name: Thing
description: A thing no action touches yet.
properties:
  id: { type: string, required: true }
EOF
os_out=$(mk_errs "$os") || true
for os_want in "name must be camelCase" "no 'create' action for Thing" "relation 'nope' is not in" \
  "sets 'nope', which is not a property of Item"; do
  case "$os_out" in *"$os_want"*) ;; *) miss "model checks: the check no longer says \"$os_want\": $os_out" ;; esac
done

# 59d. an upgrade lays the new file in a repository set up before it existed, and its check runs
#      (the repository of 59c, whose model has the entity Thing no action touches)
os_old="$TMP/ontology-split-old"; rm -rf "$os_old" && cp -R "$os" "$os_old"
dm_forget "$os_old" tools/ontology_checks.py
os_run=$(dm_json "$os_old") && os_rc=0 || os_rc=$?
[ "$os_rc" -eq 0 ] || miss "model checks: the upgrade that lays tools/ontology_checks.py ends with $os_rc"
[ -f "$os_old/tools/ontology_checks.py" ] || miss "model checks: an upgrade does not lay tools/ontology_checks.py"
case "$(json '",".join(d["created"])' <<<"$os_run")" in *tools/ontology_checks.py*) ;; *) miss "model checks: the upgrade does not report tools/ontology_checks.py as created: $os_run" ;; esac
case "$(mk_errs "$os_old")" in *"no 'create' action for Thing"*) ;; *) miss "model checks: the check does not run after the upgrade: $(mk_errs "$os_old")" ;; esac

# 59e. the entry point stays where it was: when a repository keeps its own lint in
#      tools/ontology_actions.py (one way to settle a file the upgrade marked), that lint is the
#      one tools/wiki_lint.py runs, and the shared checks do not run beside it
os_fork="$TMP/ontology-split-fork"; rm -rf "$os_fork" && cp -R "$os" "$os_fork"
cat >> "$os_fork/tools/ontology_actions.py" <<'EOF'


def lint(root, entities, error, warn):  # the repository's own checks
    error("ontology/actions.yaml", "the repository's own check ran")
EOF
os_out=$(mk_errs "$os_fork") || true
case "$os_out" in *"the repository's own check ran"*) ;; *) miss "model checks: a repository's own lint in tools/ontology_actions.py is no longer run: $os_out" ;; esac
case "$os_out" in *"name must be camelCase"*) miss "model checks: the shared checks run beside a repository's own lint: $os_out" ;; esac

echo "ok  the model checks in a file of their own (or misses reported above)"
