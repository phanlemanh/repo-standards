# 63. The glossary of the ledgers has a file of their own. tools/ledgers.py had 794 lines, six short
#     of the limit every repository is given (59a), so the glossary moved to
#     tools/ledgers_glossary.py. Nothing it does changed, `python3 tools/ledgers.py` is still where it
#     is entered, and every name it had is still read on ledgers (ledgers.Term), so the other ledger
#     tools and a repository's own code find them where they always did.
#     Sourced by tests/run.sh after tests/model_shapes.sh; uses its ROOT, S, TMP, miss and the
#     helpers of 58 (dm_new, dm_forget, dm_json).

lg_has() { case "$2" in *"$3"*) ;; *) miss "ledger glossary: $1: \"$3\" is not in: ${2:0:400}" ;; esac; }

# 63a. a repository with a wiki has the file; a plugin marketplace, which has no glossary, does not
lg="$TMP/ledgers-glossary"
dm_new "$lg" --preset ts-node --level starter >/dev/null
[ -f "$lg/tools/ledgers_glossary.py" ] || miss "ledger glossary: a new repository has no tools/ledgers_glossary.py"
lg_plugin="$TMP/ledgers-glossary-plugin"
dm_new "$lg_plugin" --preset claude-plugin --level starter >/dev/null
[ ! -e "$lg_plugin/tools/ledgers_glossary.py" ] || miss "ledger glossary: a plugin marketplace is given tools/ledgers_glossary.py"

# 63b. the glossary is added, drawn and checked through ledgers.py, as before
lg_out=$( cd "$lg" && python3 tools/ledgers.py add-term Order --definition "A thing bought." && python3 tools/ledgers.py draw && python3 tools/ledgers.py check && echo "exit=0" ) 2>&1 || true
lg_has "add-term, draw and check" "$lg_out" "exit=0"
lg_has "the glossary is not drawn with its term" "$(cat "$lg/ontology/glossary.md" 2>/dev/null)" '| `Order` | A thing bought. |  | Order |'
printf -- '---\nterm: Wrong\n---\n' > "$lg/ontology/glossary/Other.md"
lg_out=$( cd "$lg" && python3 tools/ledgers.py check 2>&1; echo "exit=$?" ) || true
lg_has "check does not refuse a wrong term" "$lg_out" "ontology/glossary/Other.md: the file name is not the term 'Wrong'"
lg_has "check does not end with 1 on a wrong term" "$lg_out" "exit=1"
rm "$lg/ontology/glossary/Other.md"

# 63c. every name of the glossary is still read on ledgers, and a name it never had is still missing
lg_names=$( cd "$lg/tools" && python3 -B - <<'PY' 2>&1
import pathlib
import ledgers

root = pathlib.Path("..")
print(ledgers.GLOSSARY_DIR, ledgers.GLOSSARY_FILE, ledgers.Term.__name__, len(ledgers.glossary_files(root)))
print("| `Order` |" in ledgers.glossary_body(root))
try:
    ledgers.no_such_name
except AttributeError as err:
    print("missing:", err)
PY
)
lg_has "the names of the glossary are not read on ledgers" "$lg_names" "ontology/glossary ontology/glossary.md Term 1"
lg_has "the glossary body is not read on ledgers" "$lg_names" "True"
lg_has "a name ledgers never had is found" "$lg_names" "missing: module 'ledgers' has no attribute 'no_such_name'"

# 63d. a plugin marketplace, with no glossary file, draws and checks what it has
lg_out=$( cd "$lg_plugin" && python3 tools/ledgers.py draw && python3 tools/ledgers.py check && echo "exit=0" ) 2>&1 || true
lg_has "draw and check without tools/ledgers_glossary.py" "$lg_out" "exit=0"

# 63e. an upgrade lays the file in a repository set up before it existed, and the glossary is drawn
lg_old="$TMP/ledgers-glossary-old"; rm -rf "$lg_old" && cp -R "$lg" "$lg_old"
dm_forget "$lg_old" tools/ledgers_glossary.py
lg_run=$(dm_json "$lg_old") && lg_rc=0 || lg_rc=$?
[ "$lg_rc" -eq 0 ] || miss "ledger glossary: the upgrade that lays tools/ledgers_glossary.py ends with $lg_rc"
case "$(json '",".join(d["created"])' <<<"$lg_run")" in *tools/ledgers_glossary.py*) ;; *) miss "ledger glossary: the upgrade does not report tools/ledgers_glossary.py as created: $lg_run" ;; esac
rm -f "$lg_old/ontology/glossary.md"
lg_out=$( cd "$lg_old" && python3 tools/ledgers.py draw 2>&1 ) || true
lg_has "the glossary is not drawn after the upgrade" "$(cat "$lg_old/ontology/glossary.md" 2>/dev/null)" '| `Order` | A thing bought. |  | Order |'

echo "ok  the glossary of the ledgers in a file of its own (or misses reported above)"
