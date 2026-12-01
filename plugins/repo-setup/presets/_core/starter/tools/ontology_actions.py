"""Actions, roles and personal data in the ontology (vendored by repo-setup).

ontology/roles.yaml
    roles:
      - { name: staff, description: Shop employees }
      - { name: manager, inherits: [staff] }
      - { name: agent, description: AI agents acting through MCP / API }

ontology/actions.yaml — what can be DONE in the domain (one definition -> types, API, MCP tools)
    actions:
      - name: placeOrder               # camelCase verb + noun
        description: A customer places an order.
        entity: Order                  # main entity (optional)
        kind: create                   # create | update | delete | query | command
        input:
          customerId: { type: ref, target: Customer, required: true }
          total: { type: number, required: true }
        output: Order                  # entity, "Entity[]", or omit
        roles: [staff, agent]          # who may run it (inherited roles count)
        agent: allowed                 # allowed | confirm | forbidden  (exposure to AI agents)
        idempotent: false
        own: [staff]                   # these roles only on what they hold (needs an own relation)
        sets: [total]                  # properties it sets; default: input fields of the same name
        relations: { places: [attach] }   # what it does to a relation: attach | detach | reassign
        status: planned                # declared, no code yet (default: live). It answers as a
                                       # `later` line does and is left out of the generated table
        states: [draft, active]        # the states of its entity it runs in (default: every state)
      - name: listOrders
        scope: { staff: own, manager: all }   # roles with own in one key: write roles or scope

Entity properties may carry `pii: true` (personal data): generated helpers redact them in
anything returned to agents or written to logs.

ontology/entities/<Name>.yaml — `lifecycle:` records what the actions do not cover. Once a repo
declares actions, each entity needs a create, query, update and delete action, or a choice:
    lifecycle:
      update: { later: "Roadmap row 12" }                        # planned: listed on every run
      delete: { never: "Kept for the accounts", decided_by: "Lan, 2026-01-05" }   # a person decided
    lifecycle: { via: Order }                                    # handled through another entity
Each property is set by a create or update action, or the entity says why not:
    not_set:
      system: [id, createdAt]                                    # the system writes them
      import: [externalCode]                                     # only an import writes them
      later: { phone: "Roadmap row 12" }
      never: { points: { reason: "Only orders earn points", decided_by: "Lan, 2026-01-05" } }
A record that has states says so, on an enum property. The moves set that property:
    states:
      property: status                                           # the enum that holds the state
      initial: draft                                             # the state of a new record
      draft: [draft]                                             # states of a draft (optional)
      moves:                                                     # by: an update or command action
        - { from: draft, to: active, by: activateOrder }
        - { from: [active, paused], to: ended, by: endOrder }
      not_reached:                                               # a state no move leads to
        paused: { later: "Roadmap row 21" }   # or { never: ..., decided_by: ... }, { import: true }

ontology/relations.yaml — a relation marked `own: true` is what "own" means for the entities it
joins. Each relation answers attach, detach and reassign: an action that names it under
`relations:`, or a choice on the relation itself:
    - from: Member
      name: keeps
      to: Listing
      own: true
      lifecycle:
        reassign: { later: "Roadmap row 14" }                   # or { never: ..., decided_by: ... }
    lifecycle: { via: Order }             # set when the order is created, gone with it, never moved
"""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any

from repo_ontology import load_yaml_file

KINDS = {"create", "update", "delete", "query", "command"}
LIFECYCLE = ("create", "query", "update", "delete")
RELATION_OPS = ("attach", "detach", "reassign")
NOT_SET = ("system", "import", "later", "never")
AGENT_MODES = {"allowed", "confirm", "forbidden"}
STATUSES = ("live", "planned")  # of an action: built, or declared with no code yet
SCOPES = ("own", "all")  # how far a role runs an action: on what it holds, or on everything
SCOPE_ALIASES = {"company": "all"}  # read as `all`
STATE_KEYS = ("property", "initial", "draft", "moves", "not_reached")  # of an entity's `states`
JSON_TYPES = {
    "string": {"type": "string"},
    "text": {"type": "string"},
    "uuid": {"type": "string", "format": "uuid"},
    "date": {"type": "string", "format": "date"},
    "datetime": {"type": "string", "format": "date-time"},
    "integer": {"type": "integer"},
    "number": {"type": "number"},
    "boolean": {"type": "boolean"},
}
TS_TYPES = {"integer": "number", "number": "number", "boolean": "boolean"}
PY_TYPES = {
    "integer": "int",
    "number": "float",
    "boolean": "bool",
    "date": "datetime.date",
    "datetime": "datetime.datetime",
}


def load_actions(root: Path) -> list[dict[str, Any]]:
    data = load_yaml_file(root / "ontology" / "actions.yaml") or {}
    items = data.get("actions") if isinstance(data, dict) else None
    return [a for a in items if isinstance(a, dict)] if isinstance(items, list) else []


def load_roles(root: Path) -> list[dict[str, Any]]:
    data = load_yaml_file(root / "ontology" / "roles.yaml") or {}
    items = data.get("roles") if isinstance(data, dict) else None
    return [r for r in items if isinstance(r, dict)] if isinstance(items, list) else []


def answering_actions(root: Path) -> list[dict[str, Any]]:
    """The actions the model checks read (lifecycle, relations, properties): every declared
    action, also one that has no code yet. A planned one answers as a `later` line does
    (`is_planned`); the properties check reads it like any other."""
    return load_actions(root)


def is_planned(action: dict[str, Any]) -> bool:
    """Declared, with no code yet: `status: planned`."""
    return action.get("status") == "planned"


def built_actions(root: Path) -> list[dict[str, Any]]:
    """The actions the running code may call: every action that is not planned."""
    return [a for a in load_actions(root) if not is_planned(a)]


def action_roles(action: dict[str, Any]) -> list[str]:
    """The roles that may run the action: `roles`, or the roles a `scope` names."""
    listed = action.get("roles") or []
    # a mapping gives its keys, as a list does its items: what the generated code always took
    roles = [str(r) for r in (listed if isinstance(listed, (list, tuple, dict)) else [listed])]
    scope = action.get("scope")
    if isinstance(scope, dict):
        roles += [str(r) for r in scope if str(r) not in roles]
    return roles


def action_entities(action: dict[str, Any]) -> list[str]:
    """The entities an action acts on: today its `entity`, or none. The model checks read it
    here, so an action that names several entities is a change in one place."""
    entity = action.get("entity")
    return [entity] if isinstance(entity, str) and entity else []


def load_relations(root: Path) -> list[dict[str, Any]]:
    data = load_yaml_file(root / "ontology" / "relations.yaml") or {}
    items = data.get("relations") if isinstance(data, dict) else None
    return [r for r in items if isinstance(r, dict)] if isinstance(items, list) else []


def _as_list(value: Any) -> list[Any]:
    if value is None:
        return []
    return list(value) if isinstance(value, (list, tuple)) else [value]


def own_roles(action: dict[str, Any]) -> list[str]:
    """Roles that may run the action only on what they hold: `own: [role]`, or the
    permission-table form `scope: {role: own}`."""
    roles = [str(r) for r in _as_list(action.get("own"))]
    scope = action.get("scope")
    if isinstance(scope, dict):
        roles += [str(r) for r, s in scope.items() if s == "own" and str(r) not in roles]
    return roles


def entity_states(data: dict[str, Any]) -> dict[str, Any] | None:
    """The `states` block of an entity as the checks and the generated code read it, or None when
    the entity declares none. Every name is a string and `from` is always a list. A move that is
    not a mapping is left out: the check reports the block as it is written."""
    block = data.get("states")
    if not isinstance(block, dict):
        return None
    moves = [
        {
            "from": [_state_name(s) for s in _as_list(m.get("from"))],
            "to": _state_name(m.get("to")),
            "by": _state_name(m.get("by")),
        }
        for m in _as_list(block.get("moves"))
        if isinstance(m, dict)
    ]
    return {
        "property": _state_name(block.get("property")),
        "initial": _state_name(block.get("initial")),
        "draft": [_state_name(s) for s in _as_list(block.get("draft"))],
        "moves": moves,
    }


def _state_name(value: Any) -> str:
    """A state as the enum's values are read: its text. A state written 0, or `off` (false to
    YAML), is a name like any other; only a missing one is empty."""
    return "" if value is None else str(value)


def state_tables(
    root: Path, entities: dict[str, dict[str, Any]]
) -> tuple[dict[str, dict[str, Any]], dict[str, list[str]]]:
    """For the generated code: entity -> its states, and action -> the states it runs in.
    Only what the running code may use: a move a planned action makes is left out, as the action
    is. An action runs in its `states`; one that names none and makes moves runs where they
    start."""
    built = {str(a.get("name") or ""): a for a in built_actions(root)}
    tables: dict[str, dict[str, Any]] = {}
    starts: dict[str, list[str]] = {}  # action -> the states the moves it makes start from
    for name, data in entities.items():
        states = entity_states(data)
        if states is None:
            continue
        moves = [m for m in states["moves"] if m["by"] in built]
        tables[name] = {**states, "moves": moves}
        for m in moves:
            known = starts.setdefault(m["by"], [])
            known.extend(s for s in m["from"] if s not in known)
    runs: dict[str, list[str]] = {}
    for aname, action in built.items():
        declared = action.get("states")
        if isinstance(declared, (list, tuple)):
            runs[aname] = [str(s) for s in declared]
        elif aname in starts:
            runs[aname] = starts[aname]
    return tables, runs


def pii_fields(entities: dict[str, dict[str, Any]]) -> dict[str, list[str]]:
    out: dict[str, list[str]] = {}
    for name, data in entities.items():
        props = data.get("properties") or {}
        fields = [p for p, s in props.items() if isinstance(s, dict) and s.get("pii")]
        if fields:
            out[name] = fields
    return out


def has_any(root: Path, entities: dict[str, dict[str, Any]]) -> bool:
    return bool(load_actions(root) or load_roles(root) or pii_fields(entities))


# ----------------------------------------------------------------------------- lint


def lint(root: Path, entities: dict[str, dict[str, Any]], error: Any, warn: Any) -> None:
    """Report problems through error(path, msg) / warn(path, msg). The checks are in
    ontology_checks.py. This stays where tools/wiki_lint.py enters, so a repository that keeps its
    own copy of this file keeps its own checks."""
    import ontology_checks  # here, not at the top: that module imports this one

    ontology_checks.lint(root, entities, error, warn)


# ----------------------------------------------------------------------------- shared


def enum_values(spec: dict[str, Any]) -> list[str]:
    """The values of an enum input field. None when it gives no list: the check says so, and the
    generated code then takes the field as a plain string."""
    values = spec.get("values")
    return [str(v) for v in values] if isinstance(values, list) else []


def json_schema(fields: dict[str, Any]) -> dict[str, Any]:
    props: dict[str, Any] = {}
    required = []
    for name, spec in fields.items():
        if not isinstance(spec, dict):
            continue
        t = spec.get("type")
        if t == "enum" and enum_values(spec):
            schema: dict[str, Any] = {"type": "string", "enum": enum_values(spec)}
        elif t == "ref":
            schema = {"type": "string", "description": f"id of {spec.get('target')}"}
        else:
            schema = dict(JSON_TYPES.get(str(t), {"type": "string"}))
        if spec.get("description"):
            schema["description"] = str(spec["description"])
        props[name] = schema
        if spec.get("required"):
            required.append(name)
    out: dict[str, Any] = {"type": "object", "properties": props, "additionalProperties": False}
    if required:
        out["required"] = required
    return out


def pascal(name: str) -> str:
    return name[:1].upper() + name[1:]


def snake(name: str) -> str:
    s = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1_\2", name)
    return re.sub(r"([a-z\d])([A-Z])", r"\1_\2", s).replace("-", "_").lower()


def _js(value: Any, indent: int = 0) -> str:
    """Python value -> TypeScript literal (double quotes, trailing commas, 2-space indent)."""
    pad, inner = "  " * indent, "  " * (indent + 1)
    if isinstance(value, bool):
        return "true" if value else "false"
    if value is None:
        return "null"
    if isinstance(value, (int, float)):
        return repr(value)
    if isinstance(value, str):
        return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'
    if isinstance(value, (list, tuple)):
        if not value:
            return "[]"
        if all(isinstance(v, (str, int, float, bool)) for v in value):
            return "[" + ", ".join(_js(v) for v in value) + "]"
        return "[\n" + "".join(f"{inner}{_js(v, indent + 1)},\n" for v in value) + pad + "]"
    if isinstance(value, dict):
        if not value:
            return "{}"
        rows = []
        for k, v in value.items():
            key = k if re.fullmatch(r"[A-Za-z_$][\w$]*", k) else _js(k)
            rows.append(f"{inner}{key}: {_js(v, indent + 1)},\n")
        return "{\n" + "".join(rows) + pad + "}"
    return _js(str(value))


def _py(value: Any, indent: int = 0) -> str:
    """Python literal with stable formatting."""
    pad, inner = "    " * indent, "    " * (indent + 1)
    if isinstance(value, dict):
        if not value:
            return "{}"
        rows = "".join(f"{inner}{_py(k)}: {_py(v, indent + 1)},\n" for k, v in value.items())
        return "{\n" + rows + pad + "}"
    if isinstance(value, (list, tuple)):
        if not value:
            return "()"
        return "(" + ", ".join(_py(v) for v in value) + ("," if len(value) == 1 else "") + ")"
    if isinstance(value, str):
        return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'
    return repr(value)


# ----------------------------------------------------------------------------- TypeScript


def gen_ts(root: Path, entities: dict[str, dict[str, Any]]) -> str:
    actions, roles, pii = built_actions(root), load_roles(root), pii_fields(entities)
    planned = [str(a["name"]) for a in load_actions(root) if is_planned(a) and a.get("name")]
    names = [str(r["name"]) for r in roles if r.get("name")]
    out = ["", "// ---- Roles, actions and personal data (ontology/roles.yaml, actions.yaml)", ""]
    out.append(
        "export type Role = " + (" | ".join(_js(n) for n in names) if names else "string") + ";"
    )
    out += ["", "export const ROLE_INHERITS: Readonly<Record<string, readonly Role[]>> = {"]
    for r in roles:
        out.append(f"  {_js(str(r['name']))}: {_js(list(r.get('inherits') or []))},")
    out += ["};", ""]
    out += [
        "/** Who runs an action, and as which role. */",
        "export interface ActionContext {",
        "  role: Role;",
        "  actor: string;",
        "}",
        "",
    ]
    for a in actions:
        fields = a.get("input") or {}
        out.append(f"export interface {pascal(str(a['name']))}Input {{")
        for fname, spec in fields.items():
            t = spec.get("type")
            ts = (
                " | ".join(_js(v) for v in enum_values(spec))
                if t == "enum" and enum_values(spec)
                else TS_TYPES.get(str(t), "string")
            )
            opt = "" if spec.get("required") else "?"
            note = f"id of {spec.get('target')}" if t == "ref" else spec.get("description")
            if note:
                out.append(f"  /** {note} */")
            out.append(f"  {fname}{opt}: {ts};")
        out += ["}", ""]
    out.append("/** Implement these in src/actions/ — one function per ontology action. */")
    out.append("export interface ActionHandlers {")
    for a in actions:
        output = str(a.get("output") or "")
        ret = f"{output.removesuffix('[]')}[]" if output.endswith("[]") else (output or "void")
        if a.get("description"):
            out.append(f"  /** {a['description']} */")
        out.append(
            f"  {a['name']}(input: {pascal(str(a['name']))}Input, ctx: ActionContext)"
            f": Promise<{ret}>;"
        )
    out += ["}", ""]
    out += [
        "export interface ActionSpec {",
        "  name: keyof ActionHandlers & string;",
        "  description: string;",
        "  entity: string | null;",
        '  kind: "create" | "update" | "delete" | "query" | "command";',
        "  roles: readonly Role[];",
        '  agent: "allowed" | "confirm" | "forbidden";',
        "  idempotent: boolean;",
        "  output: string | null;",
        "  inputSchema: Record<string, unknown>;",
        "}",
        "",
    ]
    specs = [
        {
            "name": str(a["name"]),
            "description": str(a.get("description") or ""),
            "entity": a.get("entity"),
            "kind": a.get("kind", "command"),
            "roles": action_roles(a),
            "agent": a.get("agent", "forbidden"),
            "idempotent": bool(a.get("idempotent", False)),
            "output": a.get("output"),
            "inputSchema": json_schema(a.get("input") or {}),
        }
        for a in actions
    ]
    out.append(f"export const ACTIONS: readonly ActionSpec[] = {_js(specs)};")
    if planned:
        out += [
            "",
            "/** Declared in the ontology, not built yet (status: planned): not in ACTIONS. */",
            f"export const PLANNED_ACTIONS: readonly string[] = {_js(planned)};",
        ]
    out += [
        "",
        "/** True if `role` (or a role it inherits) may run the action. */",
        "export function can(role: Role, action: ActionSpec): boolean {",
        '  if ((role as string) === "agent" && action.agent === "forbidden") return false;',
        "  const seen = new Set<string>();",
        "  const todo: string[] = [role];",
        "  while (todo.length > 0) {",
        "    const current = todo.pop() as string;",
        "    if ((action.roles as readonly string[]).includes(current)) return true;",
        "    if (seen.has(current)) continue;",
        "    seen.add(current);",
        "    todo.push(...(ROLE_INHERITS[current] ?? []));",
        "  }",
        "  return false;",
        "}",
        "",
        "/** Personal-data properties per entity (`pii: true` in the ontology). */",
        "export const PII_FIELDS: Readonly<Record<string, readonly string[]>> = "
        + _js({k: v for k, v in pii.items()})
        + ";",
        "",
        "/** Copy of `record` with personal data replaced: use before logging or agent output. */",
        "export function redactPII<T extends object>(entity: string, record: T): T {",
        "  const copy: Record<string, unknown> = { ...(record as Record<string, unknown>) };",
        "  for (const field of PII_FIELDS[entity] ?? []) {",
        '    if (field in copy) copy[field] = "[redacted]";',
        "  }",
        "  return copy as unknown as T;",
        "}",
    ]
    tables, runs = state_tables(root, entities)
    if tables:
        out += _ts_states(tables, runs)
    return "\n".join(out) + "\n"


def _ts_states(tables: dict[str, dict[str, Any]], runs: dict[str, list[str]]) -> list[str]:
    """Written only when an entity declares `states`."""
    return [
        "",
        "/** The states of a record (`states:` in its entity file). One action makes a move. */",
        "export interface EntityStates {",
        "  property: string;",
        "  initial: string;",
        "  draft: readonly string[];",
        "  moves: readonly { from: readonly string[]; to: string; by: string }[];",
        "}",
        "",
        f"export const STATES: Readonly<Record<string, EntityStates>> = {_js(tables)};",
        "",
        "/** The states an action runs in: its `states`, or else where its moves start. */",
        f"export const ACTION_STATES: Readonly<Record<string, readonly string[]>> = {_js(runs)};",
        "",
        "/** True if the action runs on a record in `state`. Not listed: every state. */",
        "export function runsIn(action: string, state: string): boolean {",
        "  return (ACTION_STATES[action] ?? [state]).includes(state);",
        "}",
    ]


# ----------------------------------------------------------------------------- Python


def gen_python(root: Path, entities: dict[str, dict[str, Any]]) -> tuple[list[str], str]:
    """Returns (extra imports, code block)."""
    actions, roles, pii = built_actions(root), load_roles(root), pii_fields(entities)
    planned = [str(a["name"]) for a in load_actions(root) if is_planned(a) and a.get("name")]
    names = [str(r["name"]) for r in roles if r.get("name")]
    imports = ["from dataclasses import dataclass", "from typing import Any, Literal, Protocol"]
    if any(
        (s or {}).get("type") in ("date", "datetime")
        for a in actions
        for s in (a.get("input") or {}).values()
    ):
        imports.insert(0, "import datetime")
    blocks: list[str] = []
    blocks.append("Role = " + (f"Literal[{', '.join(_py(n) for n in names)}]" if names else "str"))
    inherits = {str(r["name"]): tuple(r.get("inherits") or []) for r in roles}
    blocks.append(f"ROLE_INHERITS: dict[str, tuple[str, ...]] = {_py(inherits)}")
    blocks.append(
        "@dataclass(frozen=True)\nclass ActionContext:\n"
        '    """Who runs an action, and as which role."""\n\n'
        "    role: str\n    actor: str"
    )
    for a in actions:
        fields = a.get("input") or {}
        lines = [
            "@dataclass(frozen=True, kw_only=True)",
            f"class {pascal(str(a['name']))}Input:",
            f'    """Input of {a["name"]}."""',
        ]
        if fields:
            lines.append("")
        for fname, spec in fields.items():
            t = spec.get("type")
            py = (
                f"Literal[{', '.join(_py(v) for v in enum_values(spec))}]"
                if t == "enum" and enum_values(spec)
                else PY_TYPES.get(str(t), "str")
            )
            lines.append(
                f"    {snake(fname)}: {py}"
                if spec.get("required")
                else f"    {snake(fname)}: {py} | None = None"
            )
        blocks.append("\n".join(lines))
    proto = [
        "class ActionHandlers(Protocol):",
        '    """Implement in your package (one method per ontology action)."""',
    ]
    if actions:
        proto.append("")
    for i, a in enumerate(actions):
        output = str(a.get("output") or "")
        ret = f"list[{output.removesuffix('[]')}]" if output.endswith("[]") else (output or "None")
        if i:
            proto.append("")
        proto.append(
            f"    def {snake(str(a['name']))}(\n"
            f"        self, data: {pascal(str(a['name']))}Input, ctx: ActionContext\n"
            f"    ) -> {ret}: ..."
        )
    blocks.append("\n".join(proto))
    blocks.append(
        "@dataclass(frozen=True)\nclass ActionSpec:\n"
        "    name: str\n    method: str\n    description: str\n    entity: str | None\n"
        "    kind: str\n    roles: tuple[str, ...]\n    agent: str\n    idempotent: bool\n"
        "    output: str | None\n    input_type: type[Any]\n    fields: dict[str, str]\n"
        "    input_schema: dict[str, Any]"
    )
    specs = []
    for a in actions:
        fields = {f: snake(f) for f in (a.get("input") or {})}
        args = {
            "name": str(a["name"]),
            "method": snake(str(a["name"])),
            "description": str(a.get("description") or ""),
            "entity": a.get("entity"),
            "kind": a.get("kind", "command"),
            "roles": tuple(action_roles(a)),
            "agent": a.get("agent", "forbidden"),
            "idempotent": bool(a.get("idempotent", False)),
            "output": a.get("output"),
        }
        body = "".join(f"        {k}={_py(v, 2)},\n" for k, v in args.items())
        body += f"        input_type={pascal(str(a['name']))}Input,\n"
        body += f"        fields={_py(fields, 2)},\n"
        body += f"        input_schema={_py(json_schema(a.get('input') or {}), 2)},\n"
        specs.append("    ActionSpec(\n" + body + "    ),\n")
    blocks.append("ACTIONS: tuple[ActionSpec, ...] = (\n" + "".join(specs) + ")")
    if planned:
        blocks.append(
            "# Declared in the ontology, not built yet (status: planned): not in ACTIONS.\n"
            f"PLANNED_ACTIONS: tuple[str, ...] = {_py(planned)}"
        )
    blocks.append(
        "def can(role: str, action: ActionSpec) -> bool:\n"
        '    """True if `role` (or a role it inherits) may run the action."""\n'
        '    if role == "agent" and action.agent == "forbidden":\n'
        "        return False\n"
        "    todo, seen = [role], set()\n"
        "    while todo:\n"
        "        current = todo.pop()\n"
        "        if current in action.roles:\n"
        "            return True\n"
        "        if current not in seen:\n"
        "            seen.add(current)\n"
        "            todo.extend(ROLE_INHERITS.get(current, ()))\n"
        "    return False"
    )
    pii_py = {k: tuple(snake(f) for f in v) for k, v in pii.items()}
    blocks.append(f"PII_FIELDS: dict[str, tuple[str, ...]] = {_py(pii_py)}")
    blocks.append(
        "def redact_pii(entity: str, record: dict[str, Any]) -> dict[str, Any]:\n"
        '    """Copy of `record` with personal data replaced: use before logging or agents."""\n'
        "    fields = PII_FIELDS.get(entity, ())\n"
        '    return {k: ("[redacted]" if k in fields else v) for k, v in record.items()}'
    )
    tables, runs = state_tables(root, entities)
    if tables:
        blocks += _py_states(tables, runs)
    return imports, "\n\n\n".join(blocks)


def _py_states(tables: dict[str, dict[str, Any]], runs: dict[str, list[str]]) -> list[str]:
    """Written only when an entity declares `states`. Laid out as the formatter leaves it."""
    rows = []
    for name, states in tables.items():
        moves = "".join(
            "            StateMove(\n"
            f"                source={_py(m['from'])},\n"
            f"                to={_py(m['to'])},\n"
            f"                by={_py(m['by'])},\n"
            "            ),\n"
            for m in states["moves"]
        )
        rows.append(
            f"    {_py(name)}: EntityStates(\n"
            f"        property={_py(states['property'])},\n"
            f"        initial={_py(states['initial'])},\n"
            f"        draft={_py(states['draft'])},\n"
            + (f"        moves=(\n{moves}        ),\n" if moves else "        moves=(),\n")
            + "    ),\n"
        )
    return [
        "@dataclass(frozen=True)\nclass StateMove:\n"
        '    """A move: from a state in `source` to `to`, made by the action `by`."""\n\n'
        "    source: tuple[str, ...]\n    to: str\n    by: str",
        "@dataclass(frozen=True)\nclass EntityStates:\n"
        '    """The states of a record (`states:` in its entity file)."""\n\n'
        "    property: str\n    initial: str\n    draft: tuple[str, ...]\n"
        "    moves: tuple[StateMove, ...]",
        "STATES: dict[str, EntityStates] = {\n" + "".join(rows) + "}",
        "# The states an action runs in: its `states`, or else where its moves start.\n"
        "ACTION_STATES: dict[str, tuple[str, ...]] = "
        + _py({name: tuple(states) for name, states in runs.items()}),
        "def runs_in(action: str, state: str) -> bool:\n"
        '    """True if the action runs on a record in `state`. Not listed: every state."""\n'
        "    states = ACTION_STATES.get(action)\n"
        "    return states is None or state in states",
    ]
