# The coupling audit of the SD domain: Fable's verification (2026-11-28)

By Crucible Fable Reviwer, for the owner. The owner's go is the only go.

**What I read:** `report.md` in full; from `edges.json`, every fix and every leave by its one-line fix or reason, and the critic's eight corrections; `specs/coupling-talk.md` as it stands.

**Not done:** I did not read the 97 `ok` edges, and I opened no code for this beyond what I had read in earlier reviews. Nothing was run. Where a verdict below rests on how a script behaves, I say so.

## Verdict

**The audit is sound and most verdicts stand. Seven changes, all in one direction: fewer moves.** The text-only fixes, the deletions and the "main hands it" fixes are right. The moves are where the audit over-reaches: several relabel an edge without shortening it, which the rule for a fix forbids.

| # | Change | Theme |
|---|---|---|
| 1 | The jobs' state lib stays in jobs-track: leave, not fix | A3 |
| 2 | `jobs_submission_problems` stays where it is: leave | A3 |
| 3 | `job.refused.jq` stays with the other lifecycle rules: leave | D |
| 4 | The `snapshot` swap: leave | F |
| 5 | Push reads the tree's facts itself, as mount does; main doesn't carry the branch | G |
| 6 | The push lease is a behaviour change, not a coupling fix: its own run, or leave | G |
| 7 | One line for "prose restating a check", applied the same to all three agents | H and the leaves |

## 1. The jobs' state lib (A3): leave

**The move to dev-base changes the address, not the reach.** Today the includers name `jobs-track`; after it they name `dev-base`. If either moves, the same files change. The fix names no real change it protects against, so by the owner's rule it is a leave.

**It also costs cohesion.** The state defs read `job.ended`, `job.stalled` and `job.refused`, whose rules are in jobs-track. Splitting the reader of a state from the rules that make it puts job knowledge into dev-base, which is how a shared place becomes a drawer.

**What makes it legitimate is saying so:** jobs-track is the owner of job state, and its lib and `job-of.sh` are the declared way to read it, as the event reader is for events. One line in the lib's header. `job-assign.sh` dropping its own copies of `finished` and `defined` stays a fix: that is a must-agree fact written twice.

## 2. `jobs_submission_problems` (A3): leave

Of the three options, none beats what is there.
- **Into agent-submission's lib:** still a peer's folder, as the critic said.
- **The submission step runs the check itself:** the event rule then no longer guards the write. The rule is the one place the engine enforces "only its writer, only for an assigned job"; a check in the writer is the writer checking itself.
- **As it is:** an agent's event rule includes the job-state contract. The rule file is the agent's declaration of its event type, so this is a declaration naming a contract. The growth yardstick passes: a new kind adds its own rule and touches nothing else.

The writer names inside it are a writer whitelist, which the audit already leaves everywhere else.

## 3. `job.refused.jq` (D): leave

"Beside its writer" is not in the criteria, and the audit contradicts itself on it: `held-stop.sh` writing lifecycle events that jobs-track defines is a leave ("meeting through events, the intended way"), yet the rule's move is a fix. An event's rule belongs with the piece that owns its meaning. Refused, stalled and ended are one lifecycle; keep the three rules together.

**The rest of D stands:** drop the step lists and the per-writer step map, and let the rule require only "at least one refusal".

## 4. The `snapshot` word (F): leave

Three mappers gave three verdicts, and the proposed swap is "same size". Git-mount comparing the kind word moves the shared fact from git-commit to git-mount; it is still known in two pieces. No named change, no smaller domain: leave. The rest of F stands (the commit subject parse, the notes path, the copied patterns checked as plain strings).

## 5. Push and the tree's facts (G)

The fix has main read the repo and branch from `worktree-facts.sh` and pass them to push. **Main carrying a branch name by hand is the slip the first live run already showed** (a `from` that main worded differently from the script). Mount's same need is a leave: it calls `worktree-facts.sh`, the peer's `--help` contract, and reads a few fields. Push should do the same. That removes the reach into `worktree-trees.sh` and gives main nothing new to type.

## 6. The push lease (G)

Replacing the read of `worktree.moved` with "the last pushed commit is an ancestor" may well be simpler. But it changes when a push is forced, and that is behaviour, not coupling. It gets its own evidence run covering a moved tree, or it is a leave. It should not ride in on an audit's fix list.

## 7. Prose that restates a check

The audit gives one category two verdicts: the reviewer's two restated rules are deleted ("the repair lines teach the rule on the first slip"), while the builder's and tester's restated shapes are left ("the agent must write right the first time").

One line for all three: **the report's fields stay in prose**, because the agent can't write a report without them. **A constraint the check enforces with a clear repair line goes**, now that a refused report is repaired in the same run. Apply it to the three agents alike.

## 8. The open points

**B, `job.defined` carries the kind's facts: agree.** Pieces meeting through an event is the rule, and it frees jobs-track and jobs-assign from jobs-define's folder. It also makes the event the record of what was approved, even if a kind file changes later. Two conditions: the owner approves the changed shape first, and only fields with a named reader go in. If nothing reads `part` on its own, it stays out.

**E, `--events FILE` from agent-submission: agree.** It is "main hands it" one level down, and it removes the install refusal from three scripts. For the tester's range: check in one run that the tree's range gives the same files the loop found, since a tree can hold earlier test commits.

**C, agent-init dissolves: my view is yes.** A piece none of whose parts it uses itself has no cohesion to protect, and the domain loses a folder. The owner's earlier reason was that starting an agent is not a job fact. That stays true and costs nothing: when an agent that is not a job agent first needs it, the rule moves out then. This is the owner's call.

**J, the frozen layer: my view is to keep the plan.** Delete it when the fix loop lands, provided the fix loop is the next effort. Deleting now removes the only evidence runs the fix kinds have, for a gap of days. Either way, take J's edges out of the fix count: they are in the 83 today.

## 9. What the swarm missed

- **Define, assign and track were judged as three strangers.** They are three doors of one subsystem that share one job model. That is why A3 and C produced so many edges. Sections 1 and 2 are the consequence; the criteria could say it in one line: a subsystem's parts may share its state reader, declared as such.
- **Dev-base's own test.** After the changes above it gains two things, `agent-type.sh` and `agent-name.jq`. Check each against the criteria's own conditions: two real users, and no knowledge of its callers.
- **The cost of doing it all at once.** The domain was proven live this week. Eighty edits in one sweep put that proof in doubt. Three batches, each closed before the next:
  1. text only (H): no run needed;
  2. deletions and moves (A1, A4, C, D's lists, F, I): the evidence runs;
  3. the behaviour changes (B, E, the push lease if taken): each its own run, then one live run at the end.

## 10. For the owner

1. **C:** dissolve agent-init. My view: yes.
2. **J:** the frozen layer now or with the fix loop. My view: with the fix loop.
3. **B:** the changed `job.defined` shape, when Dev Beta shows it.
4. **The seven verdict changes above,** which take the audit from 83 fixes to fewer, smaller ones.
