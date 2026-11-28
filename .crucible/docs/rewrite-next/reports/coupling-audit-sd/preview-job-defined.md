# Preview: `job.defined` carries its kind's agent, part and write scope (theme B)

## Today

```json
{
  "kind": "build",
  "approval_gate": {"ref": 41, "position": 1},
  "plugins": {"language": "kotlin", "frameworks": ["spring"], "standards": ["clean-code"]},
  "input_refs": {"context": 12, "spec": 18},
  "work": {"tree": {"cut": {"repo": "/r/app", "from": "checkout"}}, "loop": {"iteration": 1}, "known_failures": []}
}
```

Three scripts open `jobs-define/kinds/build.json` at run time to learn what the kind's file says:
- `job-of.sh`: the agent;
- `agent-job.sh`: the write scope, falling back to the agent's `submissions/build.json`;
- `job-assign.sh`: the agent, the part and the write scope.

## Proposed

```json
{
  "kind": "build",
  "agent": "code-builder",
  "part": "build",
  "write_scope": "tree",
  "approval_gate": {"ref": 41, "position": 1},
  "plugins": {"language": "kotlin", "frameworks": ["spring"], "standards": ["clean-code"]},
  "input_refs": {"context": 12, "spec": 18},
  "work": {"tree": {"cut": {"repo": "/r/app", "from": "checkout"}}, "loop": {"iteration": 1}, "known_failures": []}
}
```

- **Who fills them:** `job-define.sh` copies the three fields from the kind's file. Resolve already reads that file, and the human approved the job built from it.
- **The rule checks the shape only:**
  - `agent` and `part` are lowercase words joined by dashes;
  - `write_scope` is `tree` or `report`.
- **The readers:**
  - `agent`: `job-of.sh` and `job-assign.sh`;
  - `part`: `job-assign.sh`, which turns it into the plugin skills;
  - `write_scope`: `agent-job.sh` and `job-assign.sh`.
- **What goes:** the three kinds-folder reads, the `submissions/<kind>.json` `writes` fallback, and the "jobs-define isn't beside this skill" refusals.
