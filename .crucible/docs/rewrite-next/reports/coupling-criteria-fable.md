# The coupling-hunt criteria: Fable's refinements (2026-11-28)

By Crucible Fable Reviwer, for the owner. The owner's go is the only go.

**What I read:** `specs/coupling-talk.md`. The examples come from code I read in earlier reviews; I did no audit for this.

## Verdict

**The test, the prose line and the yardstick are right. Eight refinements, most of them to keep the hunt from producing either false findings or fixes that add more than they remove.**

| # | Refinement | Answers |
|---|---|---|
| 1 | Say what "knows" means: five kinds of knowing | Question 1 |
| 2 | Name the pieces that are allowed to know: the composition points | Question 1 |
| 3 | A shared thing must not know its users | Question 1 |
| 4 | `--help` is main's contract, not a licence for peers to call each other | Question 1 |
| 5 | Prose: another skill by name is also a finding, not only its internals | Question 2 |
| 6 | Two more ways out of a bad edge: duplicate it, or delete the need | Question 3 |
| 7 | A second yardstick, and a rule for the fix | Question 3 |
| 8 | Five smells to add; one to sharpen | Question 4 |

## 1. What "knows" means

"A knows B" is judged the same way by everyone only if the kinds are listed. A knows B when A holds B's:
- **name** (a skill, script, hook, agent or kind by name);
- **place** (a path, a folder layout, a file name pattern);
- **shape** (the fields of its report, event body, note or output);
- **order** (A works only after B ran);
- **meaning** (A branches on what B is: "if the kind is build").

Each finding says which. Shape and meaning are the costly ones; name is the mildest.

## 2. Composition points may know

"Main is the only piece that knows the pieces" is not quite true, and the hunt would flag the wrong things. Three places exist to tie pieces together, and knowing is their job:
- **main**, through each skill's description and `--help`;
- **the installer**;
- **declarations**: a kind file naming its agent and part, a settings entry naming a hook, an agent file's list of preloaded skills.

A name in a declaration is not a finding. The same name in a script's logic or in prose is.

## 3. A shared thing must not know its users

The condition (a shared place, one owner, a stable contract) needs a fourth part: **it knows none of its callers.** A shared lib that branches on a kind, an agent or a calling skill is coupled upward, and that is worse than a reach-in, because every new user changes it. "Plumbing that knows kinds" is one case of this; state the general rule.

And one guard on the other side: **shared means two real users today.** Moving something down for one user is how the shared place becomes a drawer.

## 4. The `--help` contract

A `scripts/main` script with a `--help` is public to **main**. A piece's script calling a peer's `scripts/main` is still an edge to put through the three questions. It is milder than calling `scripts/internal`, but main is the one meant to connect the two.

## 5. Prose

**The line is right, and one step short.** "Never another skill's internals" leaves a SKILL.md free to say "then use the assign skill". That is a pipeline written in prose: main already has every description, and is meant to do the assembling.

So: a skill's body names no other skill, unless main can't infer the hand-over and a real slip showed it. A description says what the skill is not for in task words ("not for issues"), and adds the other skill's name only for the same reason.

**One more prose finding:** prose that restates what a script enforces or what an event holds. It knows the code, and it rots when the code moves.

## 6. Two more ways out

The third question offers an event, main handing it over, or moving the shared part down. Add:
- **Duplicate it.** The owner's rule for agents already says this: duplicate rather than couple. A few lines copied are cheaper than an edge, when the two copies are free to drift.
- **Delete the need.** Sometimes A only knows B to do something nobody asked for.

**The line between good and bad duplication:** logic that may differ per piece is free to copy. A *fact that must agree* (a path pattern, a list of verdict words, a field name) written in two pieces is coupling with no visible edge, and it needs one owner.

## 7. A second yardstick, and a rule for the fix

**Keep the yardstick** (if B moved or changed shape, what else changes?). **Add its mirror, which is the owner's success criterion:** to add a new kind, agent or host, which files outside its own folder and its declarations must change? Anything on that list is a finding.

**Rule for the fix:** it must leave the domain no larger. A fix that adds an event, an adapter or a shared lib names the real change or failure it protects against. Otherwise the verdict is "leave it", written with its reason. That verdict must exist, or the hunt will trade coupling for machinery.

**Grade each finding** by how far the yardstick reaches: one peer, several, or every new kind. The owner then reads a short ordered list, not two hundred equal lines.

## 8. Smells

**Add:**
- **A shared piece branching on its caller** (section 3).
- **A file as a hidden channel:** two pieces building the same path or reading the same note, with no owner of the pattern.
- **A fact written twice that must agree** (section 6).
- **A refusal line that names a peer** ("run X first"). Say the missing fact ("there is no job.defined") and let main find the piece.
- **A hook in one piece that fires on another piece's tool or agent names** in its logic, where a declaration should carry the name.

**Sharpen:** "parsing a peer's report or event body in detail". An event's documented body is on the allowed list, so say where the line is: reading the one field you need from an event is allowed; walking from one event to another through several bodies, or reading a peer's report, is a finding.

**Out of scope, say so:** the evidence and live-run scripts know everything by design.

## 9. Candidates I'd add (to verify, not decided)

- **`review-threads.jq`** on the agent side walks `external-review.submitted` to its `job.defined` to that job's review ref. That is the shape of two of the jobs' events known inside an agent's lib.
- **`job-assign.sh`** picks a ref's path by the event's type (`spec.approved` has it in one place, pinned reports in another).
- **`job.defined.jq`** names `build` to open an iteration.

## 10. For the owner

Two rules above are judgment calls that are yours: prose naming another skill at all (section 5), and "leave it" as an allowed verdict (section 7).
