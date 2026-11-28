# Coupling audit: software-development domain (2026-11-28)

The criteria are in `specs/coupling-talk.md`. The method:
- nine mappers, one per group of pieces, read all 245 files of `new-rewrite/domains/software-development/core`;
- a completeness critic checked their work against two mechanical scans: 318 lines where one piece names another, and 328 where an event type or kind is used outside its owner;
- every edge, with file:line, reason and proposed fix, is in `edges.json` beside this report.

Nothing is changed yet. Fable verifies these verdicts, then the owner approves the fixes.

## Counts

- **Edges:** 225 from the mappers, plus 4 the critic found that the mappers missed.
- **Verdicts:**
  - **ok:** 97, among them 21 composition points, 23 into core and 34 inside one piece;
  - **leave:** 49;
  - **fix:** 83.
- **Critic corrections:** 8, folded in below. They were inconsistent verdicts between mappers on the same edge, and one move target named two ways.
- **Unread files:** none.

The 83 fixes are many edges with few causes. They come down to the themes below. Almost every fix makes the domain smaller or keeps it the same size; the exceptions are named.

## A. Shared libs living inside a peer → move down to dev-base

1. **`agent-type.sh` (`at_base`)** lives in agent-init, which never uses it. It is sourced by five hooks in agent-submission and jobs-assign. Move it to `dev-base/scripts/lib/`. `job-assigned.sh`'s `at_base` gate can simply go.
2. **`agent-name.jq`** lives in agent-init and is included by `job-assign.sh`. Move it beside `agent-type.sh`, or into jobs-define (see C).
3. **`jobs.jq`'s state defs** live in jobs-track and are included by:
   - the agents' event rules (all of `*.submitted.jq`);
   - `job.assigned.jq`;
   - `job-assign.sh`, which also keeps its own copies of `finished`/`defined` and the report path.

   Move the state defs down to dev-base; `job-assign.sh` drops its copies. **To settle:** where `jobs_submission_problems` goes. It names agent-submission's two writer scripts.
   - The mappers proposed agent-submission's lib, included by the agents.
   - The critic objected: that is still a peer's folder.
   - The cleaner option: agent-submission's submission step runs the check itself, so the agents' rules include nothing of it.
4. **`report-hash.sh`** lives in jobs-track and is called by agent-submission. It is only a sha256 wrapper, and core already has `crucible-events/scripts/lib/sha256.sh`. Use that and delete `report-hash.sh`.

## B. Plumbing reading jobs-define's kind files → `job.defined` carries what it needs

- These scripts open `jobs-define/kinds/<kind>.json` at run time:
  - `job-of.sh`;
  - `agent-job.sh`, which also falls back to an agent's `submissions/<kind>.json` `writes`;
  - `job-assign.sh`.
- **The fix:** `job-define.sh` copies the kind's `agent`, `part` and `write_scope` into `job.defined`, since resolve already reads the kind. The three scripts read the job and stop reading kinds. This adds three body fields and removes three folder reads and a fallback.
- **Protects against:** every new kind, and any move of jobs-define, now touches the plumbing.

## C. agent-init: its pieces belong to others

agent-init holds four things, and each has an owner elsewhere:
- **`agent-files.sh` and `agent-name.jq`:** read jobs-define's kinds and proposal shape, so they would move into jobs-define. `job-card.sh` then names its own script, or writes the agent files itself.
- **`agent.initialized.jq`:** its only writer is jobs-assign's `job-assigned.sh`, so the rule would move beside its writer.
- **`agent-type.sh`:** moves to dev-base (A1).

After that, agent-init would be empty. **Owner's call:** this undoes the decision made earlier today to keep agent-init as its own piece under `jobs/`.

## D. Event rules away from their writer, and rules holding a writer's internals

- **`job.refused.jq`** sits in jobs-track. Its only writer is agent-submission's `held-stop.sh`, so move the rule beside it.
- **`job.ended.jq` and `job.stalled.jq`** list agent-submission's internal step names (`check, stamp, pin, commit, event, lock, hook`), with a step map per writer.
  - Drop the lists. Check only that `step` is one lowercase word, and keep the writer whitelist and the state checks.
  - `end-gone-jobs.sh` and `end-job.sh` then write a step word of their own.
- **The retry count:** `max_tries=2` in `held-stop.sh` is repeated in `job.ended.jq` as "gives up after its second refusal". The rule should only require at least one refusal.

## E. The agents' facts scripts reaching into jobs-track

- **The reach-in:** `tester-facts.sh`, `reviewer-facts.sh` and `reviewer-stamp-facts.sh` call jobs-track's internal `events-view.sh` and `job-of.sh` by path, and refuse when jobs-track isn't installed.
  - **The fix:** agent-submission's check and stamp steps already run under the lock. They build the view once and pass `--events FILE` (and the job) to the facts script.
- **`tester-facts.sh`'s build-files walk:** it loops over every event with a report and a commit and calls `job-of.sh` on each, to find what the build changed.
  - **The fix:** give `test` and `test-fix` `"range": "tree"`, which the machinery already supports, and use `git diff base head`. The loop goes.
- **`review-threads.jq`** walks submitted → `.body.job` → `job.defined.input_refs.review`. It should take the earlier review's seq from `job-of.sh` (or the view) instead.
- **`reviewer-stamp-facts.sh`** filters on the kinds `review`/`external-review`. Filter on `agent_type` instead.

## F. Must-agree facts written twice

- **Commit subject parsing:** `trailers.sh` parses git-commit's subject prefix `crucible(<kind>):`, and `recover-submission.sh` checks the kind from it. Delete the parse; the job is known.
- **The commit kind word `snapshot`:** written by git-worktree, read back by git-commit's `commit_is_snapshot` and used by git-mount. git-commit should not know one caller's kind.
  - **The fix:** git-commit gives back the kind it parsed, and git-mount compares it.
  - Fold `commit-snapshots.sh` and `effort-commits.sh`'s range check into one git-commit script.
- **The notes folder path:** built in both `job-assign.sh` and `notes.sh`. `job-assign.sh` should call `nt_set_dir`.
- **Copied patterns:** `mount-record.sh` copies git-worktree's tree-name regex and its `crucible/` branch prefix, and `job-frame.jq` copies `worktree-cut.sh`'s `--from` grammar. Check them only as plain one-line strings; the owner's own check refuses.

## G. The git toolbelt

- **Reaches into git-worktree's internals:** `mount-apply.sh` and `push-tree.sh` call `worktree-trees.sh` directly.
  - Mount uses `worktree-facts.sh` (main's contract) for both reads.
  - Push takes `--repo` and `--branch`, read by main from `worktree-facts.sh`.
- **`worktree-busy.sh`** scans every installed skill for a `scripts/internal/busy.sh`, and no piece provides one. Delete it (YAGNI), with `gw_require_idle` and its calls in five scripts and their Requires lines.
- **The push lease** reads git-worktree's `worktree.moved` events and the cut seq. Use the last `push.made` commit and `merge-base --is-ancestor` instead.
- **`worktree-snapshot.sh`** pre-checks the identity through `identity-get.sh`. Drop it; `commit-object.sh` already refuses.

## H. Text only: help, refusal and prose lines naming a peer

The largest group by count; each is a one-line rewording:
- **Help lines naming their callers:**
  - `commits-merge.sh`, `commit-object.sh`, `commit-snapshots.sh`;
  - `worktree-trees.sh`;
  - `tester-facts.sh`, `reviewer-facts.sh`;
  - `commit-message.sh`, `commit-tree.sh`.
  
  They become "Run by the domain's scripts; not for main to call."
- **Refusal lines naming a peer's script:** "run agent-files.sh", "cut it with worktree-cut.sh", "recover-submission.sh", "(git-identity)" in five places, and write-scope naming jobs-define's kinds folder. Each should say the missing fact instead.
- **Agent prose:**
  - the three agent descriptions say "Dispatched by main for a … job" and list the kinds;
  - the builder and the tester name each other;
  - the reviewer restates two rules its scripts enforce.
- **Plugin prose:**
  - the TypeScript, Kotlin and PHP plugins name React, Next.js and Laravel;
  - the React plugin names three language plugins;
  - PHP's review plugin names "the builder's format step".
- **Skill prose:** `remotes/SKILL.md` names `(trackers)`, and `git-push`'s and `git-identity`'s SKILL.md restate what their scripts enforce.

## I. Small deletions

- **`trailers.sh`:** drop the setup trailers (language, frameworks, standards, model).
- **`jobs_view`:** drop `lens`. The reviewer reads `plugins.standards[0]` itself.
- **`tester-facts.sh`:** drop the check on the reviewer's `ask` vocabulary.
- **`rc_stamped`:** the reviewer lists agent-submission's stamp keys. `report-check.sh` should refuse the stamp keys it owns itself.
- **`review-threads.jq`:** drop the `remote-review.fetched` type check and select by seq.
- **`report-check.sh`:** copy one `git status --porcelain` line instead of calling git-worktree's internal `worktree-uncommitted.sh`.

## J. Not this audit: the frozen `job.dispatched` layer

- **What the mappers flagged:** `job.dispatched.jq`, `iteration.jq`, `job.assigned.jq`'s second shape, the legacy branches in `jobs.jq` and `end-gone-jobs.sh`, and the fix-kind reads of `.job.findings`, `.sent_back` and `.earlier`.
- **Why it's out:** these are dead in practice (no `job-dispatch.sh` or `assign-job.sh` exists in the domain). The handoff already plans to delete them when the fix loop (build-fix, test-fix, re-review) moves onto `job.defined`.
- **Owner's call:** do the fix loop first and delete the layer then, as planned, or delete it now and accept that the fix kinds have no path until the fix loop lands.

## Leave (49)

Each has its reason in `edges.json`. The main ones:
- **The agent-submission hooks calling jobs-track's `agent-job.sh`:** a hook can't be handed the job, and this is the one search.
- **The working commit and the git tools calling git-commit and git-identity's main:** git-commit is the one owner of signed commits.
- **Writer whitelists in event rules:** they are each event's own authority contract.
- **Must-agree facts that fail closed when they drift:** the branch guard in `commit-tree.sh`, the pinned path check in `events-view.sh`, and the `reports/<x>/<seq>.json` pattern in remotes.
- **Report grammar in both prose and check:** the agent must write right the first time.
- **Duplicated plugin logic:** free to differ.

## Growth yardstick (after the fixes)

- **A new kind:** its kind file, its agent's submission and its rules. No plumbing file changes, once B and the step lists in D are done.
- **A new agent:** its folder. The installer and `agent-type.sh` find it by its `submissions/` folder.
- **A new host:** `remotes/scripts/lib/<host>.jq` plus the host check in `remote.sh`.

## Owner's decision (2026-11-28)

If Fable approves, every fix is done, including C (agent-init dissolves into its owners) and J (the frozen `job.dispatched` layer is deleted now).

## Fable's verification (2026-11-28): `fable-verification.md`

Sound, with seven verdict changes, all toward fewer moves. They are folded in here and override the themes above:
1. **A3, `jobs.jq`'s state defs:** leave, in jobs-track. Its header says jobs-track owns job state and this lib is the way to read it. `job-assign.sh` dropping its own copies stays a fix.
2. **A3, `jobs_submission_problems`:** leave as it is.
3. **D, `job.refused.jq`:** leave, in jobs-track. Dropping the step lists and the retry count still stands.
4. **F, the `snapshot` swap:** leave.
5. **G, push:** don't have main carry `--repo`/`--branch`. Push calls `worktree-facts.sh` itself, as mount does.
6. **G, the push lease:** a behaviour change, so it gets its own evidence run with a moved tree. Without that run, leave it.
7. **H, agent prose:** one line for all three agents. Report fields stay. A constraint that a check enforces with a clear repair line goes.

On the open points:
- **B:** agreed. The owner approves the shape first (`preview-job-defined.md`), and only fields with a reader go in.
- **E:** agreed. One run checks that the tester's tree range gives the same files as the loop did.
- **C:** dissolve (owner: yes).
- **J:** delete now (owner: yes).

**The sweep, in three batches:**
1. Text only.
2. Deletions and moves, with evidence runs.
3. Behaviour changes, each with its own run. Then one live run.

## Done (2026-11-28, uncommitted)

**Batch 1, text only:**
- Help lines no longer name their callers.
- Refusal lines say the missing fact, not a peer's script.
- "(git-identity)" is gone from the help and refusal lines.
- The agent descriptions name no main or kinds, and the builder and tester no longer name each other.
- Fable's rule 7 is applied to all three agents.
- The plugins no longer name other plugins.
- remotes, git-push and git-identity's SKILL.md are fixed.

**Batch 2, deletions and moves:**
- **C: reversed (owner, Fable approved).** agent-init stays one piece: how a job agent is put together, in one place.
  - Its four parts are back.
  - It has its own `SKILL.md`.
  - Its libs' headers declare them the one way to read an agent's composition.
  - dev-base holds nothing about agents or jobs.
  - The audit's reason, "none of its parts used by itself", describes a piece whose job is to be used, like jobs-track's state lib. It is not a lack of cohesion, so the next audit must not dissolve it again.
- **A4:** `report-hash.sh` is deleted. The pin, recovery and the view hash through core's `sha256.sh`.
- **D:** the step lists and the retry count are out of `job.ended` and `job.stalled`. The no-stop writers use their own step word, `gone`.
- **jobs-assign:** `job-assign.sh` uses the jobs lib (`jobs_finish`, `jobs_view`'s report) and the notes lib.
- **The jobs lib's header** says jobs-track owns job state.
- **F:**
  - `trailers.sh` no longer parses the commit subject;
  - `mount-record` checks plain one-word names. `job-frame`'s `--from` check is left as it is: the first live run showed main writing "from main", which the cut script refuses, so resolve copying its forms is earned by a real slip.
- **G:**
  - `worktree-busy.sh` and every busy check are deleted;
  - the snapshot's identity pre-check is dropped.
- **I:**
  - the setup trailers are dropped;
  - `lens` is out of the job view;
  - the tester no longer checks the reviewer's `ask` words;
  - the threads type check is dropped;
  - `report-check.sh` reads the tree's status itself.

**Batch 3:**
- **E:** agent-submission's check and stamp steps build the events view once and pass `--events FILE` to the facts scripts. This narrows the edge; it doesn't remove it. The facts scripts still call `job-of.sh`, the jobs lib's declared door, and `reviewer-facts.sh` gained one such call for the earlier review. The earlier review's fetch now comes through `job-of.sh`. The stamp IDs filter on the agent type, not on kinds.

**Every evidence run is green:**

| Run | Checks |
|---|---|
| agent-jobs | 69 |
| build-agent | 412 |
| test-agent | 118 |
| review-agent | 114 |
| jobs-1 | 44 |
| jobs-2 | 66 |
| remotes | 49 |
| internals-guard | 64 |
| git-commit | 103 |
| git-worktree | 284 |
| git-mount | 163 |
| git-push | 85 |
| dev-base | 71 |
| trackers | passed |
| installed | passed |

dev-base's INT case flakes only under parallel load.

## Departures from the plan, with reasons

- **J is reverted, not done.** The owner's go was "if Fable approves", and Fable's view was to delete it with the fix loop. The run showed why: all four agent evidence runs write their fixture jobs through `job.dispatched`, not only the fix kinds. The layer goes with the fix loop.
- **`worktree-trees.sh` moved to git-worktree's `scripts/main`,** so mount and push call git-worktree's contract, not an internal.
  - Fable's alternative, push calling `worktree-facts.sh`, needs a `--repo` push can't know without the tree list.
  - Main never has to type a branch.
- **Left (leave), with reasons:**
  - **The tester's build files keep the loop.** A tree's range also covers earlier iterations' builds and tests, so it isn't the same file set; the loop reads the iteration's builds through `job-of.sh`, the declared door.
  - **`rc_stamped`** stays, like the builder's and tester's lists, which were already leaves: it only sharpens a message.
  - **The push lease** is a behaviour change with no named coupling cost (Fable, point 6).
- **`rs_lens`** reads the job's first standard, falling back to a frozen job's own `lens` until J.
- **B: leave (owner, 2026-11-28).** The readers of the kind files are all in the jobs subsystem, a new kind changes none of them, and no move of jobs-define is planned. `job-resolve.jq`'s header declares the kind files as the subsystem's contract. Then one live run.

## After Fable's code verification (`fable-sweep-verification.md`)

- `end-job.sh`'s two lines name `recover-submission.sh` again: main has no other way to learn it.
- **Watch item:** nothing asks whether a tree is in use before a move, discard or drop. Nothing asked before the sweep either.
- **The trackers run is not all stubs.** Its "a real issue" cases read a public GitHub issue (cli/cli) through the installed `gh`, read-only. Its failure cases use stand-ins. **Owner, 2026-11-28: keep it real**, so the run reads that issue on the owner's `gh` login.
