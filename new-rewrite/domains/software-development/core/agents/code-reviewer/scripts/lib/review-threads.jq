# The threads an external review judges, a jq module: load it with jq -L
# <the skills folder> and include "code-reviewer/scripts/lib/review-threads".
# Input: the effort's events as events-view.sh prints them, each fetch with
# its pinned threads under report; $job the job as job-of.sh prints it.

def rt_fetch($seq): first(.[] | select(.seq == $seq)) // null;

# The threads fetch $seq read, or null for none.
def rt_read($seq): if $seq == null then null else rt_fetch($seq) | if . == null then null else .report.threads end end;

# A thread's fingerprint: what makes it changed when it moves.
def rt_mark: {resolved, comments: [.comments[] | {id, updated}]};

# {threads, judge}: threads every thread of the job's fetch, {id, source,
# role} of the comment that opened it; judge the ids of those a reviewer
# opened that are new or changed since fetch $earlier, the one the job's
# earlier judgement read, all of them when it is null. Null when the job
# names no review.
def rt_threads($job; $earlier):
	if ($job.refs.review // null) == null then null
	else (rt_fetch($job.refs.review) | .report.threads // []) as $now
		| (rt_read($earlier) // []) as $then
		| ($then | map({key: .id, value: rt_mark}) | from_entries) as $seen
		| {threads: [$now[] | {id} + (.comments[0] | {source, role})],
		   judge: [$now[] | select(.comments[0].role == "reviewer")
			| select(($seen[.id] // null) != rt_mark) | .id]}
	end;
