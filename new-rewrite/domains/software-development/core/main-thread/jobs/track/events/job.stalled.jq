# job.stalled: a job whose report was accepted, but whose hand-in didn't
# finish: {job, iteration, fix_round?, agent, step, fault}, the stamps the
# job's own, fault the line the human was told. The report is kept; main
# finishes the hand-in or gives it up. Written by fault-stalled.sh, when the
# stop hook fails after the report was accepted, step the step that
# failed; or by end-gone-jobs.sh or end-job.sh, step gone, for a job whose
# agent is gone with its report pinned and no submission. A job stalls once.
include "jobs-track/scripts/lib/jobs";
def writers: ["fault-stalled.sh", "end-gone-jobs.sh", "end-job.sh"];
.event as $e | $e.body as $b | .prior as $all
| (if writers | index([$e.by]) then empty else "job.stalled is written only by \(writers | join(", "))" end),
  ((($b | keys) - ["job", "iteration", "fix_round", "agent", "step", "fault"])[] | "\(.) is not a job.stalled field"),
  (if $b.step | jobs_word then empty else "step must be the step that failed, one lowercase word" end),
  (if $b.fault | jobs_one_line then empty else "fault must be the one line the human was told" end),
  (if ($b.job | type) != "number" or ($all | jobs_dispatch($b.job)) == null then "job must be the seq of a dispatched job"
   else ($all | jobs_state($b.job)) as $state
	| (if $state == "assigned" then empty else "job \($b.job) is \($state); only a running job stalls" end),
	  (if $b | has("agent") then empty else "agent must be the agent job \($b.job) is assigned to" end),
	  ($all | jobs_stamp_problems($b))
   end)
