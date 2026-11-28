# The coupling sweep in the code: Fable's verification (2026-11-28)

By Crucible Fable Reviwer, for the owner. The owner's go is the only go.

**What I read:** the code part of `sweep.diff` in full (all 67 files' changes; the context lines of the last two thirds skimmed, the changed lines read), `rescan-names.diff`, `report.md`'s "Done" and "Departures", and in the code as it stands: `job-assigned.sh`, the git-identity skill and card script, the three agents' ID checks, and every place that names `recover-submission.sh`.

**Not done:** nothing was run; the green counts are Dev Beta's. I did not read the evidence part of the diff, or files the sweep didn't change.

## Verdict

**Verified, with one change needed and one small move I recommend.** The sweep did what the audit judged: the fixes are done as written, the leaves and departures hold, and I found no new reach-in. The name scan agrees (318 lines naming another piece, now 281), and the new `dev-base` lines in it are the moves, not new knowledge.

| # | Point | Kind |
|---|---|---|
| 1 | A stalled job's way out is no longer findable by main | Change needed |
| 2 | `agent-name.jq` belongs in jobs-define, not dev-base | Recommended |
| 3 | E narrowed the edge; it did not remove it. Say so | Wording in the report |
| 4 | Nothing now asks whether a tree is in use; nothing did before | Watch item |

## 1. The stalled job: the one pointer main had is gone

**`end-job.sh` used to end two lines with "…with agent-submission's scripts/main/recover-submission.sh". The sweep reworded both to say only the fact:** the hand-in "waits to be finished or given up".

**That is right by the letter of the criteria and wrong here.** Agent-submission has no SKILL.md, so main has no description that leads to that script, and no other line main sees names it on this path. (When the stop hook itself faults, its own message still gives the full command; that path is fine.) A job whose agent is gone with its report pinned would leave main knowing the state and not the way out.

**This is the exception the owner's rule allows:** a link main can't infer. Put the script's path back in those two lines of `end-job.sh`. The other reworded refusals are fine: each points at a fact whose owner has a skill main can find (the identity, the tree cut, the agent files hint printed at the card).

## 2. `agent-name.jq`

It moved to dev-base beside `agent-type.sh`. The two are not alike:
- **`agent-type.sh`** is used by agent-submission and jobs-assign, two different subsystems, and holds one layout fact. Dev-base is right.
- **`agent-name.jq`** is used by jobs-define and jobs-assign only, both parts of jobs, and it holds how a job's plugins map to skill names. That is job knowledge sitting in the shared place.

It belongs in jobs-define, which writes the agent files, with jobs-assign including it as a sibling, the same way the kind files are now declared the jobs subsystem's contract. Small, and it keeps dev-base to things that know nothing of jobs.

## 3. E: narrowed, not removed

The facts scripts no longer build the events view; they are handed it. But all three still call jobs-track's `job-of.sh` and still refuse when jobs-track isn't installed, and `reviewer-facts.sh` gained one new call to it (for the earlier judgement's review). That is consistent with the lib's new header, which declares `job-of.sh` the way to read job state, and I accept it. The report's "Done" should say "handed the events; still read jobs through the declared door", so nobody later counts this edge as gone.

## 4. Trees in use

The busy check is deleted from five tree scripts and from mount. It asked every installed skill for a `busy.sh`, and none exists, so nothing changes in behaviour. What it leaves visible: nothing stops a tree being moved, discarded or dropped while a job's agent works in it. Not this sweep's doing and not to fix now; a watch item for real use.

## 5. Checked and holding

- **The prose removals each have a check behind them:** a finding's `id` (the reviewer's rule refuses it with a repair line), IDs in a challenge's text, IDs in the tester's free text. The reviewer's "change nothing but your report" is the write-scope hook's. The git-identity line about a missing signing key is in the card script's own contract.
- **`job-assigned.sh` without the agent-type test:** it now acts only on a claim note of the same type, which was always the real test.
- **`job.ended` and `job.stalled`:** the step lists and the retry count are out; the writer lists and the state checks stay.
- **`job-assign.sh`:** uses the jobs lib for "finished" and the report path, and the notes lib for its folder. Its own copies are gone.
- **The plugins** name no other plugin; the wording that replaced the names still reads clearly.
- **The departures** (J kept, `worktree-trees.sh` as a main script, the three leaves, the lens fallback) are as described.

## 6. For the live run

- Watch each reworded refusal when main meets it: does main find the next step without the script's name? That is the test of the "say the missing fact" rule, and section 1 is the case I expect to fail.
- "trackers: passed" in the table: confirm that run used stubs and no call on the owner's tracker login.

## 7. For the owner

Nothing to decide. One change before the live run (section 1); section 2 is Dev Beta's to take or leave.
