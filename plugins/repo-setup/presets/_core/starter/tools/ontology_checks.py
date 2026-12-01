"""The model checks: what tools/wiki_lint.py says about the actions, the roles, the relations
and the entities of the ontology (vendored by repo-setup).

The shape of those files is described at the top of ontology_actions.py, which loads them and
generates code from them. The checks are entered through ontology_actions.lint.

    lint              the table of actions and the roles
    lint_lifecycle    every entity answers create, query, update and delete, or records a choice
    lint_relations    every relation answers attach, detach and reassign; what `own` needs
    lint_properties   every property is set by a create or update action, or says why not
    lint_states       an entity that declares states: its moves, and where each action runs
"""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any

from ontology_actions import (
    AGENT_MODES,
    JSON_TYPES,
    KINDS,
    LIFECYCLE,
    NOT_SET,
    RELATION_OPS,
    SCOPE_ALIASES,
    SCOPES,
    STATE_KEYS,
    STATUSES,
    _as_list,
    action_entities,
    action_roles,
    answering_actions,
    entity_states,
    enum_values,
    is_planned,
    load_actions,
    load_relations,
    load_roles,
    own_roles,
)
from repo_ontology import YamlError, load_yaml_file

DECIDED_BY = "'never' needs decided_by: the person who decided, never the agent that wrote the file"
NOT_REACHED = "give later: <where>, never: <reason> with decided_by, or import: true"


def lint(root: Path, entities: dict[str, dict[str, Any]], error: Any, warn: Any) -> None:
    """Report problems through error(path, msg) / warn(path, msg)."""
    if not _lint_lists(root, error):
        return  # a file that is not YAML: the checks below read it
    roles = load_roles(root)
    role_names = [str(r.get("name")) for r in roles]
    rpath = "ontology/roles.yaml"
    for r in roles:
        if not r.get("name"):
            error(rpath, "each role needs a name")
        parents = r.get("inherits") or []
        if not isinstance(parents, list):
            error(rpath, f"role '{r.get('name')}': inherits must be a list of role names")
            parents = []
        for parent in parents:
            if parent not in role_names:
                error(rpath, f"role '{r.get('name')}' inherits unknown role '{parent}'")
    if len(set(role_names)) != len(role_names):
        error(rpath, "duplicate role names")

    apath = "ontology/actions.yaml"
    seen: set[str] = set()
    for a in load_actions(root):
        name = str(a.get("name") or "")
        label = f"action '{name}'"
        if not re.fullmatch(r"[a-z][A-Za-z0-9]*", name):
            error(apath, f"{label}: name must be camelCase (e.g. placeOrder)")
        if name in seen:
            error(apath, f"{label}: duplicate name")
        seen.add(name)
        if not a.get("description"):
            warn(apath, f"{label}: missing description")
        entity = a.get("entity")
        if entity is not None and not isinstance(entity, str):
            error(apath, f"{label}: entity must be the name of one entity")
        elif entity and entity not in entities:
            error(apath, f"{label}: entity '{entity}' not found")
        if not _is_one_of(a.get("kind", "command"), KINDS):
            error(apath, f"{label}: kind must be one of {', '.join(sorted(KINDS))}")
        if not _is_one_of(a.get("agent", "forbidden"), AGENT_MODES):
            error(apath, f"{label}: agent must be one of {', '.join(sorted(AGENT_MODES))}")
        granted = action_roles(a)
        if a.get("agent", "forbidden") == "forbidden" and "agent" in granted:
            error(
                apath,
                f"{label}: lists role 'agent' but agents are forbidden: "
                "set agent: allowed or confirm, or remove the role",
            )
        out = str(a.get("output") or "").removesuffix("[]")
        if out and out not in entities:
            error(apath, f"{label}: output '{a.get('output')}' is not an entity")
        listed = a.get("roles") or []  # one name alone is a list of one, as in action_roles
        for role in listed if isinstance(listed, (list, dict)) else [listed]:
            if role_names and str(role) not in role_names:
                error(apath, f"{label}: role '{role}' is not in ontology/roles.yaml")
        _lint_status_and_scope(a, label, role_names, error)
        if not granted:
            warn(apath, f"{label}: no roles: nobody may run it")
        exposed = a.get("agent") in ("allowed", "confirm") and "agent" in role_names
        if exposed and not _role_allows("agent", granted, roles):
            warn(apath, f"{label}: exposed to agents but role 'agent' may not run it")
        inputs = a.get("input") or {}
        if not isinstance(inputs, dict):
            error(apath, f"{label}: input must be a mapping of field -> {{type: ...}}")
            inputs = {}
        if not all(isinstance(field, str) for field in inputs):
            error(apath, f"{label}: input field names must be text: quote them or rename them")
        for field, spec in inputs.items():
            if not isinstance(spec, dict) or not _is_one_of(
                spec.get("type"), {*JSON_TYPES, "enum", "ref"}
            ):
                error(apath, f"{label}: input '{field}' needs a valid type")
            elif spec["type"] == "ref" and not _is_one_of(spec.get("target"), entities):
                error(
                    apath, f"{label}: input '{field}' ref target '{spec.get('target')}' not found"
                )
            elif spec["type"] == "enum" and not enum_values(spec):
                error(apath, f"{label}: input '{field}' enum needs values")
    lint_lifecycle(root, entities, error, warn)
    lint_relations(root, entities, error, warn)
    lint_properties(root, entities, error, warn)
    lint_states(root, entities, error, warn)


def _is_one_of(value: Any, allowed: Any) -> bool:
    """`value` is one of `allowed`; a list or a mapping written there is not (nor does it stop
    the check)."""
    return isinstance(value, str) and value in allowed


def _lint_lists(root: Path, error: Any) -> bool:
    """actions.yaml, roles.yaml and relations.yaml each hold one list under their own key, and
    each item of it is a mapping. The loaders pass over an item that is not one, so it is said
    here: actions written as a list of names would be read as no actions, and every check that
    waits for an action would say nothing. False when a file is not YAML."""
    readable = True
    for key in ("actions", "roles", "relations"):
        path = f"ontology/{key}.yaml"
        try:
            data = load_yaml_file(root / "ontology" / f"{key}.yaml")
        except YamlError as exc:
            error(path, f"invalid YAML: {exc}")
            readable = False
            continue
        items = (data.get(key) or []) if isinstance(data, dict) else None
        if data is not None and not isinstance(items, list):
            error(path, f"{key} must be a list: {key}: [...]")
            continue
        if key == "relations":  # tools/wiki_lint.py says "each relation must be a mapping"
            continue
        for item in items or []:
            if not isinstance(item, dict):
                error(path, f"each {key[:-1]} must be a mapping, not '{str(item)[:60]}'")
    return readable


def _lint_status_and_scope(
    a: dict[str, Any], label: str, role_names: list[str], error: Any
) -> None:
    """`status` is live or planned. `scope` is another way to write `roles` with `own`: its keys
    are roles of the model, each runs the action on its own or on all, and neither `roles` nor
    `own` stands beside it."""
    apath = "ontology/actions.yaml"
    if "status" in a and a["status"] not in STATUSES:
        error(apath, f"{label}: status must be one of: {', '.join(STATUSES)}")
    if "scope" not in a:
        return
    scope, widths = a["scope"], " or ".join(SCOPES)
    if not isinstance(scope, dict) or not scope:
        error(apath, f"{label}: scope must be a mapping of role -> {widths}")
        return
    for other in ("roles", "own"):
        if a.get(other):
            error(apath, f"{label}: writes both {other} and scope: keep one")
    for role, width in scope.items():
        if role_names and role not in role_names:
            error(apath, f"{label}: scope names role '{role}', which is not in ontology/roles.yaml")
        if not isinstance(width, str) or SCOPE_ALIASES.get(width, width) not in SCOPES:
            error(apath, f"{label}: scope.{role} must be {widths}")


def lint_lifecycle(root: Path, entities: dict[str, dict[str, Any]], error: Any, warn: Any) -> None:
    """Once a repo declares actions, every entity answers create / query / update / delete:
    an action of that kind, or a choice recorded under `lifecycle:` in the entity file."""
    if not load_actions(root):
        return
    covered: dict[tuple[str, str], str] = {}  # (entity, kind) -> the action that does it
    planned: dict[tuple[str, str], str] = {}  # the same, for an action with no code yet
    for a in answering_actions(root):
        answers = planned if is_planned(a) else covered
        for ent in action_entities(a):
            answers.setdefault((ent, str(a.get("kind") or "command")), str(a.get("name") or ""))
    for name, data in entities.items():
        path = f"ontology/entities/{name}.yaml"
        life = data.get("lifecycle")
        if life is None:
            life = {}
        if not isinstance(life, dict):
            error(path, "lifecycle must be a mapping: {via: <Entity>} or one entry per operation")
            continue
        for key in life:
            if key != "via" and key not in LIFECYCLE:
                allowed = ", ".join(("via", *LIFECYCLE))
                error(path, f"lifecycle.{key}: unknown key (use one of: {allowed})")
        if "via" in life:
            via = life["via"]
            if via == name:
                error(path, "lifecycle.via: an entity cannot be handled through itself")
            elif via not in entities:
                error(path, f"lifecycle.via: '{via}' is not an entity")
            continue
        for kind in LIFECYCLE:
            action, entry = covered.get((name, kind)), life.get(kind)
            if entry is None:
                if not action and (name, kind) in planned:
                    where = _planned(planned[(name, kind)])
                    warn(path, f"{name}: '{kind}' is planned, not built ({where})")
                elif not action:
                    error(
                        path,
                        f"no '{kind}' action for {name}: add one to ontology/actions.yaml "
                        f"(entity: {name}, kind: {kind}), or record the choice here as "
                        f"lifecycle.{kind}: {{later: <where it is planned>}} or "
                        "{never: <reason>, decided_by: <the person who decided>}",
                    )
                continue
            if action:
                stale = f"lifecycle.{kind} is out of date: {action} now does it, remove the entry"
                warn(path, stale)
            problem = _choice_problem(entry)
            if problem:
                error(path, f"lifecycle.{kind}: {problem}")
            elif entry.get("later") and not action:
                warn(path, f"{name}: '{kind}' is planned, not built ({entry['later']})")


def _planned(action: str) -> str:
    """Where a planned action is planned: in the table of actions, under its own name."""
    return f"action {action} has status: planned"


def _choice_problem(entry: Any) -> str | None:
    """What is wrong with a recorded choice: {later: ...} or {never: ..., decided_by: ...}."""
    if not isinstance(entry, dict) or bool(entry.get("later")) == bool(entry.get("never")):
        return "give either later: <where> or never: <reason>"
    if entry.get("never") and not entry.get("decided_by"):
        return DECIDED_BY
    return None


def _is_names(value: Any) -> bool:
    return isinstance(value, list) and all(isinstance(v, str) for v in value)


def _handled_through(name: str, entities: dict[str, dict[str, Any]]) -> list[str]:
    """The entity, then every entity it is handled through (lifecycle.via), nearest first."""
    chain = [name]
    while True:
        life = (entities.get(chain[-1]) or {}).get("lifecycle")
        via = life.get("via") if isinstance(life, dict) else None
        if via not in entities or via in chain:
            return chain
        chain.append(via)


def lint_relations(root: Path, entities: dict[str, dict[str, Any]], error: Any, warn: Any) -> None:
    """Once a repo declares actions: an action a role runs only on its "own" records needs a
    relation marked `own: true` that says what "own" means, and every relation answers attach /
    detach / reassign: an action that names it, or a choice under `lifecycle:` on the relation."""
    if not load_actions(root):
        return
    actions = answering_actions(root)
    apath, rpath = "ontology/actions.yaml", "ontology/relations.yaml"
    relations = load_relations(root)
    by_name: dict[str, list[dict[str, Any]]] = {}
    for r in relations:
        by_name.setdefault(str(r.get("name") or ""), []).append(r)

    done: dict[tuple[int, str], str] = {}  # (relation, operation) -> the action that does it
    planned: dict[tuple[int, str], str] = {}  # the same, for an action with no code yet
    for a in actions:
        label, links = f"action '{a.get('name')}'", a.get("relations")
        if links is None:
            continue
        if not isinstance(links, dict):
            error(
                apath,
                f"{label}: relations must be a mapping of relation name -> "
                f"{', '.join(RELATION_OPS)}",
            )
            continue
        for rname, ops in links.items():
            found = by_name.get(str(rname), [])
            if not found:
                error(apath, f"{label}: relation '{rname}' is not in {rpath}")
            elif len(found) > 1:
                error(
                    apath,
                    f"{label}: relation '{rname}' is the name of {len(found)} relations: "
                    "give each its own name",
                )
            for op in _as_list(ops):
                if op not in RELATION_OPS:
                    allowed = ", ".join(RELATION_OPS)
                    error(
                        apath,
                        f"{label}: relation '{rname}': unknown operation '{op}' "
                        f"(use one of: {allowed})",
                    )
                elif len(found) == 1:
                    answers = planned if is_planned(a) else done
                    answers.setdefault((id(found[0]), op), str(a.get("name") or ""))

    own_ends: set[str] = set()
    for r in relations:
        label = f"{r.get('from')} -{r.get('name')}-> {r.get('to')}"
        if "own" in r and not isinstance(r["own"], bool):
            error(rpath, f"{label}: own must be true or false")
        elif r.get("own"):
            own_ends.update((str(r.get("from")), str(r.get("to"))))
        acted = {op: done[(id(r), op)] for op in RELATION_OPS if (id(r), op) in done}
        later = {op: planned[(id(r), op)] for op in RELATION_OPS if (id(r), op) in planned}
        _lint_relation_changes(r, label, acted, later, error, warn)

    for a in actions:
        roles = own_roles(a)
        if not roles:
            continue
        label = f"action '{a.get('name')}'"
        for role in _as_list(a.get("own")):
            if role not in action_roles(a):
                error(apath, f"{label}: own lists role '{role}', which is not in its roles")
        if not action_entities(a):
            error(apath, f"{label}: own needs entity: the thing a role may hold")
        for ent in action_entities(a):
            if ent not in entities or own_ends.intersection(_handled_through(ent, entities)):
                continue
            error(
                apath,
                f"{label}: {', '.join(roles)} may run it only on their own {ent}, but no relation "
                f"says what 'own' means: add a relation between the entity that holds the role "
                f"and {ent} to {rpath} and mark it own: true (a relation to the entity {ent} is "
                "handled through, lifecycle.via, counts too)",
            )


def _lint_relation_changes(
    r: dict[str, Any],
    label: str,
    acted: dict[str, str],
    later: dict[str, str],
    error: Any,
    warn: Any,
) -> None:
    """`acted`: operation -> the action that does it. `later`: the same for a planned action."""
    rpath = "ontology/relations.yaml"
    life = r.get("lifecycle")
    if life is None:
        life = {}
    if not isinstance(life, dict):
        error(
            rpath,
            f"{label}: lifecycle must be a mapping: {{via: <Entity>}} or one entry per operation",
        )
        return
    for key in life:
        if key != "via" and key not in RELATION_OPS:
            allowed = ", ".join(("via", *RELATION_OPS))
            error(rpath, f"{label}: lifecycle.{key}: unknown key (use one of: {allowed})")
    if "via" in life:
        if life["via"] not in (r.get("from"), r.get("to")):
            error(
                rpath,
                f"{label}: lifecycle.via: '{life['via']}' is not one of its ends "
                f"({r.get('from')}, {r.get('to')})",
            )
        for op, doer in acted.items():
            error(
                rpath,
                f"{label}: lifecycle.via says the link never changes, but {doer} does "
                f"'{op}': remove via and answer each operation",
            )
        return
    missing = []
    for op in RELATION_OPS:
        action, entry = acted.get(op), life.get(op)
        if entry is None:
            # many-to-many: moving a link is a detach and an attach, not a third operation
            asked = op != "reassign" or r.get("cardinality") != "many-to-many"
            if asked and not action and op in later:
                warn(rpath, f"{label}: '{op}' is planned, not built ({_planned(later[op])})")
            elif asked and not action:
                missing.append(op)
            continue
        if action:
            stale = (
                f"{label}: lifecycle.{op} is out of date: {action} now does it, remove the entry"
            )
            warn(rpath, stale)
        problem = _choice_problem(entry)
        if problem:
            error(rpath, f"{label}: lifecycle.{op}: {problem}")
        elif entry.get("later") and not action:
            warn(rpath, f"{label}: '{op}' is planned, not built ({entry['later']})")
    if missing:
        error(
            rpath,
            f"{label}: no answer for {', '.join(missing)}: for each, add "
            f"relations: {{{r.get('name')}: [<operation>]}} to the action that does it in "
            "ontology/actions.yaml, or record the choice on the relation as "
            "lifecycle.<operation>: {later: <where it is planned>} or "
            "{never: <reason>, decided_by: <the person who decided>}. A link that is set when "
            "one end is created and never changes is one line: lifecycle: {via: <that entity>}",
        )


def lint_properties(root: Path, entities: dict[str, dict[str, Any]], error: Any, warn: Any) -> None:
    """Once a repo declares actions, every property of an entity that has a create or update
    action is set by one (`sets: [...]`, or an input field of the same name), or the entity says
    why not under `not_set:`."""
    if not load_actions(root):
        return
    apath = "ontology/actions.yaml"
    set_by: dict[str, dict[str, str]] = {}  # entity -> property -> the action that sets it
    written: set[str] = set()  # entities with a create or update action
    for a in answering_actions(root):
        aname, kind = str(a.get("name") or ""), a.get("kind", "command")
        label, explicit = f"action '{aname}'", "sets" in a
        if explicit and not _is_names(a["sets"]):
            error(apath, f"{label}: sets must be a list of property names")
            continue
        if explicit and not action_entities(a):
            error(apath, f"{label}: sets needs entity: the thing whose properties it sets")
            continue
        inputs = a.get("input") or {}
        names = a["sets"] if explicit else list(inputs if isinstance(inputs, dict) else {})
        for ent in action_entities(a):
            if kind in ("create", "update"):
                written.add(ent)
            elif not explicit:
                continue
            props = (entities.get(ent) or {}).get("properties")
            props = props if isinstance(props, dict) else {}
            for p in names:
                if p in props:
                    set_by.setdefault(ent, {}).setdefault(str(p), aname)
                elif explicit and ent in entities:
                    error(apath, f"{label}: sets '{p}', which is not a property of {ent}")

    for name, data in entities.items():
        path = f"ontology/entities/{name}.yaml"
        props = data.get("properties")
        props = props if isinstance(props, dict) else {}
        setters = set_by.get(name, {})
        recorded = _lint_not_set(name, path, data.get("not_set"), props, setters, error, warn)
        life = data.get("lifecycle")
        if name not in written or (isinstance(life, dict) and "via" in life):
            continue
        answered = {*setters, *recorded, *_held_by_moves(data, props)}
        missing = [str(p) for p in props if p not in answered]
        if missing:
            error(
                path,
                f"{name}: no create or update action sets {', '.join(missing)}: name them in an "
                "action in ontology/actions.yaml (sets: [...], or an input field of the same "
                "name), or record why here under not_set: system: [...] when the system writes "
                "them, import: [...] when only an import does, "
                "later: {<property>: <where it is planned>} or "
                "never: {<property>: {reason: <why>, decided_by: <the person who decided>}}",
            )


def _held_by_moves(data: dict[str, Any], props: dict[str, Any]) -> set[str]:
    """The properties the moves of the entity's `states` block set, so no action needs to. A block
    that names no property may mean any enum property: none is asked for until it names one (and
    lint_states says the block is wrong, so the model is red meanwhile)."""
    if "states" not in data:
        return set()
    named = (entity_states(data) or {}).get("property")
    if named:
        return {named}
    return {str(p) for p, s in props.items() if isinstance(s, dict) and s.get("type") == "enum"}


def _lint_not_set(
    name: str,
    path: str,
    block: Any,
    props: dict[str, Any],
    setters: dict[str, str],
    error: Any,
    warn: Any,
) -> set[str]:
    """Check an entity's `not_set:` block; return the properties it accounts for."""
    recorded: set[str] = set()
    if block is None:
        return recorded
    if not isinstance(block, dict):
        error(path, f"not_set must be a mapping with any of: {', '.join(NOT_SET)}")
        return recorded
    planned: dict[str, list[str]] = {}  # where it is planned -> properties
    for key, value in block.items():
        if key not in NOT_SET:
            error(path, f"not_set.{key}: unknown key (use one of: {', '.join(NOT_SET)})")
            continue
        if key in ("system", "import"):
            if not _is_names(value):
                error(path, f"not_set.{key} must be a list of property names")
                continue
            entries: dict[Any, Any] = dict.fromkeys(value)
        elif not isinstance(value, dict):
            shape = "<where it is planned>" if key == "later" else "{reason: ..., decided_by: ...}"
            error(path, f"not_set.{key} must be a mapping of property -> {shape}")
            continue
        else:
            entries = value
        for p, entry in entries.items():
            if p not in props:
                error(path, f"not_set.{key}: '{p}' is not a property of {name}")
                continue
            recorded.add(p)
            if p in setters:
                warn(
                    path,
                    f"not_set.{key}: '{p}' is out of date: {setters[p]} now sets it, remove it",
                )
            if key == "later" and not entry:
                error(path, f"not_set.later.{p}: say where it is planned")
            elif key == "later" and p not in setters:
                planned.setdefault(str(entry), []).append(p)
            elif key == "never" and not (isinstance(entry, dict) and entry.get("reason")):
                error(path, f"not_set.never.{p}: give reason: <why> and decided_by: <person>")
            elif key == "never" and not entry.get("decided_by"):
                error(path, f"not_set.never.{p}: {DECIDED_BY}")
    for where, names in planned.items():
        warn(path, f"{name}: setting {', '.join(names)} is planned, not built ({where})")
    return recorded


def lint_states(root: Path, entities: dict[str, dict[str, Any]], error: Any, warn: Any) -> None:
    """Once a repo declares actions, an entity that declares `states:` is held to it: the state is
    an enum property, every state that is named is one of its values, every state but the first
    is reached by a move or says why not, and a move is made by an update or command action of the
    entity. An action runs in the states it names, and an update does not write the state."""
    actions = load_actions(root)
    if not actions:
        return
    by_name = {str(a.get("name") or ""): a for a in actions}
    machines: dict[str, tuple[str, list[str]]] = {}  # entity -> its state property, the values
    starts: dict[str, list[tuple[str, str, str]]] = {}  # action -> (entity, from, to) per move
    for name, data in entities.items():
        if "states" not in data:
            continue
        found = _lint_entity_states(name, data, by_name, error, warn)
        if found is None:
            continue
        machines[name] = found[0], found[1]
        for by, state, to in found[2]:
            starts.setdefault(by, []).append((name, state, to))
    for a in actions:
        _lint_action_states(a, entities, machines, starts, error)


def _lint_entity_states(
    name: str, data: dict[str, Any], by_name: dict[str, dict[str, Any]], error: Any, warn: Any
) -> tuple[str, list[str], list[tuple[str, str, str]]] | None:
    """Check one entity's `states:` block. Returns its state property, the values of that
    property and (action, from, to) for every move an action of the entity makes; None when the
    block names no enum property, so nothing else can be asked."""
    path = f"ontology/entities/{name}.yaml"
    block, states = data["states"], entity_states(data)
    if not isinstance(block, dict) or states is None:
        error(path, "states must be a mapping with property, initial and moves")
        return None
    for key in block:
        if key not in STATE_KEYS:
            error(path, f"states.{key}: unknown key (use one of: {', '.join(STATE_KEYS)})")
    prop, props = states["property"], data.get("properties")
    spec = props.get(prop) if isinstance(props, dict) else None
    if not prop:
        error(path, "states.property: name the enum property that holds the state")
        return None
    if not isinstance(spec, dict) or spec.get("type") != "enum":
        error(path, f"states.property: '{prop}' is not an enum property of {name}")
        return None
    if not isinstance(spec.get("values"), list) or not spec["values"]:
        error(path, f"states.property: '{prop}' has no list of values")
        return None
    values = [str(v) for v in spec["values"]]

    def known(where: str, state: str) -> bool:
        if state not in values:
            error(path, f"{where} '{state}' is not a value of {prop} ({', '.join(values)})")
        return state in values

    initial = states["initial"]
    if not initial:
        error(path, "states.initial: say the state of a record that was just created")
    else:
        known("states.initial:", initial)
    for state in states["draft"]:
        known("states.draft:", state)
    raw = block.get("moves")
    if raw is not None and not (isinstance(raw, list) and all(isinstance(m, dict) for m in raw)):
        error(
            path,
            "states.moves must be a list of {from: <state or states>, to: <state>, by: <action>}",
        )
    reached, made = _lint_moves(name, states["moves"], known, by_name, error, warn)
    recorded = _lint_not_reached(
        name, block.get("not_reached"), prop, values, initial, reached, error, warn
    )
    missing = [s for s in values if s != initial and s not in reached and s not in recorded]
    if missing and initial in values:
        error(
            path,
            f"{name}: no move reaches {', '.join(missing)}: add a move to states.moves, or record "
            "why under states.not_reached: <state>: {later: <where it is planned>}, "
            "{never: <reason>, decided_by: <the person who decided>} or {import: true}",
        )
    return prop, values, made


def _lint_moves(
    name: str,
    moves: list[dict[str, Any]],
    known: Any,
    by_name: dict[str, dict[str, Any]],
    error: Any,
    warn: Any,
) -> tuple[dict[str, str], list[tuple[str, str, str]]]:
    """Check the moves of one entity. `known(where, state)` reports a state that is not a value.
    Returns state -> the action that moves a record to it, and (action, from, to) for every move
    an update or command action of the entity makes."""
    path = f"ontology/entities/{name}.yaml"
    reached: dict[str, str] = {}
    made: list[tuple[str, str, str]] = []
    for move in moves:
        sources, to, by = move["from"], move["to"], move["by"]
        label = f"{', '.join(sources) or '?'} -> {to or '?'}"
        if not (sources and to and by):
            error(path, f"states.moves: {label}: give from, to and by")
            continue
        valid = [s for s in sources if known("states.moves: from", s)]
        # a move from a state to itself brings no record to it
        if known("states.moves: to", to) and any(s != to for s in sources):
            reached.setdefault(to, by)
        doer = by_name.get(by)
        if doer is None:
            error(path, f"states.moves: {label}: '{by}' is not an action in ontology/actions.yaml")
            continue
        kind, on = str(doer.get("kind") or "command"), action_entities(doer)
        if kind not in ("update", "command") or name not in on:
            error(
                path,
                f"states.moves: {label}: {by} ({kind}, on {', '.join(on) or 'no entity'}) cannot "
                f"make it: a move is made by an update or command action of {name}",
            )
            continue
        if is_planned(doer):
            warn(path, f"{name}: the move {label} is planned, not built ({_planned(by)})")
        made += [(by, s, to) for s in valid]
    return reached, made


def _lint_not_reached(
    name: str,
    block: Any,
    prop: str,
    values: list[str],
    initial: str,
    reached: dict[str, str],
    error: Any,
    warn: Any,
) -> set[str]:
    """Check `states.not_reached`; return the states it accounts for."""
    path, recorded = f"ontology/entities/{name}.yaml", set()
    if block is None:
        return recorded
    if not isinstance(block, dict):
        error(path, f"states.not_reached must be a mapping of state -> a choice: {NOT_REACHED}")
        return recorded
    for key, entry in block.items():
        state = str(key)
        if state not in values:
            listed = ", ".join(values)
            error(path, f"states.not_reached: '{state}' is not a value of {prop} ({listed})")
            continue
        recorded.add(state)
        if state == initial or state in reached:
            why = (
                "it is the state of a new record"
                if state == initial
                else f"{reached[state]} moves a record to it"
            )
            warn(path, f"states.not_reached.{state} is out of date: {why}, remove the entry")
            continue
        chosen = [
            k for k in ("later", "never", "import") if isinstance(entry, dict) and entry.get(k)
        ]
        if len(chosen) != 1:
            error(path, f"states.not_reached.{state}: {NOT_REACHED}")
        elif chosen == ["never"] and not entry.get("decided_by"):
            error(path, f"states.not_reached.{state}: {DECIDED_BY}")
        elif chosen == ["later"]:
            warn(path, f"{name}: state '{state}' is planned, not reached ({entry['later']})")
    return recorded


def _lint_action_states(
    a: dict[str, Any],
    entities: dict[str, dict[str, Any]],
    machines: dict[str, tuple[str, list[str]]],
    starts: dict[str, list[tuple[str, str, str]]],
    error: Any,
) -> None:
    """`machines`: entity -> its state property and the values. `starts`: action -> (entity,
    from, to) for each move it makes."""
    apath, label, on = "ontology/actions.yaml", f"action '{a.get('name')}'", action_entities(a)
    if a.get("kind") == "update":
        # what it sets: `sets`, or its input fields of the same name (as lint_properties reads it)
        sets = _as_list(a.get("sets")) if "sets" in a else list(a.get("input") or {})
        for ent in on:
            if ent in machines and machines[ent][0] in sets:
                error(
                    apath,
                    f"{label}: sets {machines[ent][0]}, the state of {ent}: a state changes only "
                    f"through a move (states.moves in ontology/entities/{ent}.yaml)",
                )
    if "states" not in a:
        return
    declared = a["states"]
    named = isinstance(declared, list) and all(isinstance(s, (str, int, float)) for s in declared)
    if not (named and declared):
        error(apath, f"{label}: states must be a list of states of its entity")
        return
    declared = [str(s) for s in declared]  # as the values of the enum are read
    if not on:
        error(apath, f"{label}: states needs entity: the thing whose states it names")
    for ent in on:
        if ent in entities and "states" not in entities[ent]:
            error(
                apath,
                f"{label}: states needs an entity that declares states ({ent} has no states block)",
            )
        prop, values = machines.get(ent, ("", declared))
        for state in declared:
            if state not in values:
                listed = ", ".join(values)
                error(
                    apath,
                    f"{label}: states names '{state}', which is not a value of {ent}.{prop} "
                    f"({listed})",
                )
    for ent, state, to in starts.get(str(a.get("name") or ""), []):
        if state not in declared:
            error(
                apath,
                f"{label}: makes the move {state} -> {to} of {ent}, but its states do not list "
                f"{state}",
            )


def _role_allows(role: str, allowed: list[str], roles: list[dict[str, Any]]) -> bool:
    inherits = {str(r.get("name")): _as_list(r.get("inherits")) for r in roles}
    todo, seen = [role], set()
    while todo:
        current = todo.pop()
        if current in allowed:
            return True
        if current not in seen:
            seen.add(current)
            todo.extend(inherits.get(current, []))
    return False
