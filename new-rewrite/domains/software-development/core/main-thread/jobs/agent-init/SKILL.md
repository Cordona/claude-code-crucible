---
name: jobs-agent-init
description: Writes the agent file each defined job's agent starts from - its base agent with the job's plugins preloaded, named for that set. Use while the human reads a jobs card, so the files are there when the jobs start. Writes agent files only; starts no agent.
---

# Agent init

A fresh agent starts from its agent file, and Claude Code reads a new agent file only from the next turn. So write the jobs' agent files with `agent-files.sh` while the human reads the jobs card, from the proposal the card shows.

The scripts you run are in this skill's `scripts/main/` folder; each one's `--help` is its contract.
