# 58. A repository with screens has the table of actions from birth. The design layer lays a sample
#     model beside its reference screen: one entity, one role, and an action for each thing the
#     screen does. Without `ontology/actions.yaml` the check that every entity answers create,
#     query, update and delete says nothing, and the design-assembly plugin has nothing to join its
#     screens to (docs/three-repo-boundaries.md, «Nguồn "đối tượng × việc"»; docs/seam-contracts.md,
#     section 9). Sourced by tests/run.sh after tests/seams.sh; uses its ROOT, S, TMP, json, miss
#     and the helpers of 51l (mk_errs, mk_shape).

dm_new() { # <dir> <apply arguments...>: a repository set up from nothing
  rm -rf "$1" && mkdir -p "$1" && git -C "$1" init -q -b main
  python3 "$S/apply.py" --target "$1" --var project_name=D --var description=x --var owner=acme "${@:2}"
}
# dm_ids <repo> passed|failed: the ids doctor lists there (passed is a list of ids, failed of checks)
dm_ids() { python3 "$S/doctor.py" --target "$1" --json 2>/dev/null | json '",".join(sorted(r if isinstance(r, str) else r["id"] for r in d["'"$2"'"]))'; }

dm_screen() { # <repo>: nothing, or where the sample model and the reference screen differ
  python3 - "$1" <<'PY'
import pathlib, re, sys
repo = pathlib.Path(sys.argv[1])
sys.path.insert(0, str(repo / "tools"))
from repo_ontology import load_yaml_file

data = (repo / "src/example/data.ts").read_text(encoding="utf-8")
calls = sorted(re.findall(r"^export function (\w+)\(", data, flags=re.M))
fields = re.search(r"^export type Item = \{([^}]*)\}", data, flags=re.M)
fields = sorted(re.findall(r"(\w+):", fields.group(1))) if fields else []
out = []
try:
    actions = sorted(a["name"] for a in load_yaml_file(repo / "ontology/actions.yaml")["actions"])
    props = sorted(load_yaml_file(repo / "ontology/entities/Item.yaml")["properties"])
except (OSError, KeyError, TypeError) as e:
    print(f"the model cannot be read ({e!r})")
    sys.exit(0)
if actions != calls:
    out.append(f"the screen calls {calls}, the model has the actions {actions}")
if props != fields:
    out.append(f"the screen's Item has {fields}, the model's Item has {props}")
print("; ".join(out))
PY
}

# 58a. at birth, on both surfaces: the three files are there, the model passes its own check, and it
#      is where the plugin's readers look. The check now runs: an entity with no action is red.
for dm_surface in tool content; do
  dm="$TMP/design-model-$dm_surface"
  dm_new "$dm" --preset react-vite --level starter --with design --var design_surface="$dm_surface" >/dev/null
  for dm_file in ontology/actions.yaml ontology/roles.yaml ontology/entities/Item.yaml; do
    [ -f "$dm/$dm_file" ] || miss "design model ($dm_surface): a new repository with the design layer has no $dm_file"
  done
  [ -z "$(mk_errs "$dm")" ] || miss "design model ($dm_surface): the sample model fails its own check: $(mk_errs "$dm")"
  [ -z "$(mk_shape "$dm" problems)" ] || miss "design model ($dm_surface): the sample model is not where the plugin reads it: $(mk_shape "$dm" problems)"

  # 58b. the sample model is the reference screen's: an action for each function the screen calls,
  #      and the properties of Item are the fields of its type.
  dm_out=$(dm_screen "$dm")
  [ -z "$dm_out" ] || miss "design model ($dm_surface): the sample model is not the reference screen's: $dm_out"
done


dm="$TMP/design-model-tool"
cat > "$dm/ontology/entities/Thing.yaml" <<'EOF'
name: Thing
description: A thing no action touches yet.
properties:
  id: { type: string, required: true }
EOF
case "$(mk_errs "$dm")" in *"no 'create' action for Thing"*"no 'delete' action for Thing"*) ;; *) miss "design model: an entity with no action passes in a repository with screens: $(mk_errs "$dm")" ;; esac
rm "$dm/ontology/entities/Thing.yaml"

# 58c. sample code is laid when its layer arrives, never later. A repository that had the design
#      layer before the sample model existed is not given it by an upgrade: by then it may hold a
#      model of its own. A repository that takes the layer now gets all of it.
dm_forget() { # <repo> <path...>: as if a release before the file existed had set the repository up
  python3 - "$@" <<'PY'
import json, pathlib, sys
repo, paths = pathlib.Path(sys.argv[1]), sys.argv[2:]
manifest = repo / ".repo-setup.json"
data = json.loads(manifest.read_text(encoding="utf-8"))
for key in paths:
    assert key in data["files"], key
    del data["files"][key]
    data.get("file_versions", {}).pop(key, None)
    (repo / key).unlink()
manifest.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
PY
}
dm_json() { python3 "$S/apply.py" --target "$1" --json "${@:2}" 2>/dev/null; }
dm_old="$TMP/design-model-old"; rm -rf "$dm_old" && cp -R "$dm" "$dm_old"
dm_forget "$dm_old" ontology/actions.yaml ontology/roles.yaml ontology/entities/Item.yaml
dm_run=$(dm_json "$dm_old") && dm_rc=0 || dm_rc=$?
[ "$dm_rc" -eq 0 ] || miss "design model: an upgrade of a repository that never had the sample model ends with $dm_rc"
[ "$(json 'sorted(k for k in d["created"] if k.startswith("ontology/"))' <<<"$dm_run")" = "[]" ] \
  || miss "design model: an upgrade puts the sample model into a repository that had the design layer: $(json 'd["created"]' <<<"$dm_run")"
[ "$(json 'sorted(k for k in d["skipped"] if k.startswith("ontology/"))' <<<"$dm_run")" = "['ontology/actions.yaml', 'ontology/entities/Item.yaml', 'ontology/roles.yaml']" ] \
  || miss "design model: the upgrade does not say it left the sample model out: $(json 'd["skipped"]' <<<"$dm_run")"
[ ! -e "$dm_old/ontology/actions.yaml" ] || miss "design model: the upgrade wrote ontology/actions.yaml"
# The repository's own table at that path is not a conflict, and is not touched.
printf 'actions: []\n' > "$dm_old/ontology/actions.yaml"
dm_run=$(dm_json "$dm_old") && dm_rc=0 || dm_rc=$?
[ "$dm_rc" -eq 0 ] || miss "design model: a repository's own ontology/actions.yaml makes the upgrade end with $dm_rc"
[ "$(json 'd["conflict"]' <<<"$dm_run")" = "[]" ] || miss "design model: a repository's own ontology/actions.yaml is a conflict: $(json 'd["conflict"]' <<<"$dm_run")"
[ "$(cat "$dm_old/ontology/actions.yaml")" = "actions: []" ] || miss "design model: the upgrade changed the repository's own ontology/actions.yaml"
# The layer arrives now: all of its sample comes with it, the model and the reference screen.
dm_late="$TMP/design-model-late"
dm_new "$dm_late" --preset react-vite --level starter >/dev/null
dm_run=$(dm_json "$dm_late" --with design) || true
for dm_file in ontology/actions.yaml ontology/roles.yaml ontology/entities/Item.yaml src/example/data.ts; do
  [ -f "$dm_late/$dm_file" ] || miss "design model: a repository that takes the design layer later has no $dm_file"
done
# The rule is for every sample, not for these three files: the reference screen too.
dm_gone="$TMP/design-model-gone"; rm -rf "$dm_gone" && cp -R "$dm" "$dm_gone"
dm_forget "$dm_gone" src/example/data.ts
dm_run=$(dm_json "$dm_gone") || true
[ ! -e "$dm_gone/src/example/data.ts" ] || miss "design model: an upgrade adds sample code of a layer the repository already had (src/example/data.ts)"

# 58d. doctor scores it: a repository with the design layer has a table of actions with an action
#      in it. A repository without the layer is not asked.
case ",$(dm_ids "$dm" passed)," in *",design_actions,"*) ;; *) miss "design model: doctor does not pass design_actions on a new repository with the design layer: failed $(dm_ids "$dm" failed)" ;; esac
case ",$(dm_ids "$dm_old" failed)," in *",design_actions,"*) ;; *) miss "design model: doctor passes design_actions on an empty table of actions: failed $(dm_ids "$dm_old" failed)" ;; esac
rm "$dm_old/ontology/actions.yaml"
case ",$(dm_ids "$dm_old" failed)," in *",design_actions,"*) ;; *) miss "design model: doctor passes design_actions with no table of actions: failed $(dm_ids "$dm_old" failed)" ;; esac
dm_plain="$TMP/design-model-plain"
dm_new "$dm_plain" --preset ts-node --level starter >/dev/null
case ",$(dm_ids "$dm_plain" passed),$(dm_ids "$dm_plain" failed)," in *",design_actions,"*) miss "design model: doctor asks a repository without the design layer for a table of actions" ;; esac

# 58e. what the rule above reads is what .repo-setup.json records. A record this plugin cannot read
#      stops the run and says which key, and nothing is written. Read anyway, a unit it names wrongly
#      gave no files, so a sample of that unit missing from the record was laid (src/main.tsx of
#      the stack, when the preset is wrong and the right one is on the command line); a level it
#      does not know stopped the run with a traceback, after it had written files.
dm_tree() { ( cd "$1" && find . -path ./.git -prune -o -type f -print | sort | xargs cksum ); }
dm_broken() { # <what> <python that edits the record m> <the words the refusal must hold> [apply args]
  rm -rf "$dm.broken" && cp -R "$dm" "$dm.broken"
  python3 -c "import json,sys; f=sys.argv[1]; m=json.load(open(f)); $2; json.dump(m, open(f,'w'), indent=2)" "$dm.broken/.repo-setup.json"
  dm_forget "$dm.broken" src/example/data.ts src/main.tsx
  dm_before=$(dm_tree "$dm.broken")
  dm_rc=0; dm_out=$(python3 "$S/apply.py" --target "$dm.broken" "${@:4}" 2>&1) || dm_rc=$?
  [ "$dm_rc" = 2 ] || miss "design model: $1: the run does not stop with 2 ($dm_rc): ${dm_out:0:300}"
  case "$dm_out" in *Traceback*) miss "design model: $1: the run stops with a traceback: ${dm_out:0:300}" ;; esac
  case "$dm_out" in *".repo-setup.json"*"$3"*) ;; *) miss "design model: $1: the refusal does not name the file and \"$3\": ${dm_out:0:300}" ;; esac
  [ "$(dm_tree "$dm.broken")" = "$dm_before" ] || miss "design model: $1: the refused run changed the repository"
}
dm_broken "a level this plugin does not know" "m['level'] = 'gold'" "level 'gold'" --level starter
dm_broken "a preset this plugin does not know" "m['preset'] = 'old-stack'" "preset 'old-stack'" --preset react-vite
dm_broken "an archetype this plugin does not know" "m['archetype'] = 'old-shape'" "archetype 'old-shape'" --archetype none
dm_broken "a deploy target this plugin does not know" "m['deploy'] = 'old-host'" "deploy 'old-host'" --deploy none
dm_broken "capabilities that are not a list" "m['capabilities'] = 'design'" "capabilities"
dm_broken "capabilities written as null" "m['capabilities'] = None" "capabilities"
rm -rf "$dm.broken" && cp -R "$dm" "$dm.broken" && printf '{ "preset": "react-vite",\n' > "$dm.broken/.repo-setup.json"
dm_before=$(dm_tree "$dm.broken")
dm_rc=0; dm_out=$(python3 "$S/apply.py" --target "$dm.broken" --preset react-vite 2>&1) || dm_rc=$?
[ "$dm_rc" = 2 ] && case "$dm_out" in *".repo-setup.json"*"not JSON"*) true ;; *) false ;; esac \
  || miss "design model: a .repo-setup.json that is not JSON is read as none ($dm_rc): ${dm_out:0:300}"
[ "$(dm_tree "$dm.broken")" = "$dm_before" ] || miss "design model: a .repo-setup.json that is not JSON let the run change the repository"

echo "ok  the sample model of the design layer (or misses reported above)"
