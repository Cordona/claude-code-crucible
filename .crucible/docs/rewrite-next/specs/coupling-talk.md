# Coupling: what it is and what we hunt (criteria, refined with Fable, 2026-11-28)

The criteria come from the talk with the owner, refined with Fable (`reports/coupling-criteria-fable.md`). The owner decided the two open calls on 2026-11-28 (marked **Decided**).

**Scope:** the software-development domain only, `new-rewrite/domains/software-development/`.
- Core is out of scope and gets its own re-review later. SD depending down on core is not a finding.
- Evidence and live-run scripts are out of scope.

## The rule

Pieces float. Each one is loosely coupled and highly cohesive, and main assembles them to do any task.
- Main is the only piece that knows the pieces.
- Pieces never know their peers. They meet through events, or main hands them what they need.

**A bad edge:** A knows about B, and A could do its job perfectly well without knowing B.

**"Knows" comes in five kinds.** Each finding names which one:
- **name:** A writes B's name;
- **place:** A knows where B lives, or its file layout;
- **shape:** A reads B's data in detail;
- **order:** A works only if B ran first;
- **meaning:** A branches on what B is.

## Who may know

**Composition points** assemble pieces, so knowing them is their job:
- main;
- the installer;
- declarations: a kind file naming its agent, a settings or matcher entry, an agent file's preloaded skills.

A name in a declaration is not a finding. The same name in logic or prose is.

## What isn't coupling

Depending down on something whose job is to be shared:
- a declared shared library;
- the event writer and reader;
- one event field you need.

The conditions:
- **The shared thing lives in a shared place** (dev-base, core), with one owner and a stable contract. The same lib inside a peer's folder is a reach-in, even when the code is the same.
- **A shared thing knows none of its callers.** A shared lib that branches on a kind or an agent is coupled upward, which is worse than a reach-in.
- **Shared means two real users today.** Otherwise the shared place becomes a drawer.

**`--help` is main's contract.** A script calling a peer's `scripts/main` is still an edge to judge, though a milder one than calling its `internal`.

## Prose

Prose doesn't know other prose.
- The exceptions are wrapper docs, whose job is to index or compose: the global CLAUDE.md, and a SKILL.md as the front door of its own folder.
- A SKILL.md may name its own folder's pieces.
- Agent prose names none of the plumbing: no scripts, hooks, kinds, events or main. That rule stands already.
- **Decided (owner, 2026-11-28):** a skill's body names no other skill at all, because "then use X" is a pipeline written in prose. The only exception is a link main can't infer that a real slip has shown is needed. Descriptions say "not for" in task words, not skill names.
- Also a finding: prose that restates what a script enforces or an event holds.

## Per edge: three questions

1. Does A need to know B at all?
2. If it does, is B a composition point, a shared lib or contract, or a peer?
3. If B is a peer, how should A get it instead:
   - an event;
   - main handing it over (a path, a ref, a value);
   - moving the shared part down into a shared place;
   - duplicating it: logic that may differ is free to copy (the owner's rule for agents);
   - deleting the need.

**The line on duplicates:** a fact that must agree everywhere, such as a path pattern, verdict words or a field name, written twice is coupling with no visible edge.

## The yardsticks

- **Change:** if B moved or changed shape, what else would have to change? More than B's own folder and its declarations means a finding.
- **Growth** (the owner's success criterion): to add a new kind, agent or host, which files outside its own folder and declarations must change?
- **Grade by reach:** one peer, then several, then every new kind.

## The rule for a fix

- A fix leaves the domain no larger.
- A fix that adds an event, an adapter or a shared lib names the real change it protects against.
- **Decided (owner, 2026-11-28):** when it can't name one, the verdict is "leave it", with the reason. Audits must not grow into over-engineering: YAGNI wins.

## Smells that point at an edge

- Sourcing another piece's lib, or calling its `scripts/internal`.
- One `.jq` or `.sh` used by several pieces but owned by one of them.
- A shared piece branching on its caller.
- Hard-wired installed names, folder layout or file names of a peer.
- Shape:
  - walking from event to event through their bodies;
  - reading a peer's report;
  - one field you need is allowed.
- A file as a hidden channel: the same path built in two pieces.
- A must-agree fact written twice.
- Plumbing that knows kinds (`build`, `review`, and so on).
- Ordering coupling: a piece that works only if another ran first, with no event saying so.
- A refusal line naming a peer ("run X first"). Say the missing fact instead.
- A hook's logic holding another piece's tool or agent names.

## Known candidates (to verify, not decided)

- **agent-init's libs** (`agent-type.sh`, `agent-name.jq`) live in a main-thread peer, and agent-side hooks source them.
- **jobs-track's `events-view.sh` and `job-of.sh`** are read by the agents' facts scripts and hooks. Are they the shared door to the pinned log, or a reach-in?
- **dev-base's helpers** (`run-timed`, `repo-of`, `safe-link`): check each one has two real users and knows none of its callers.
- **`agent-submission/scripts/main`** sits on the agent side and is used by main.
- **`review-threads.jq`** walks from submitted to job.defined to the review ref.
- **`job-assign.sh`** picks a ref's path by event type.
- **`job.defined.jq`** names `build`.
