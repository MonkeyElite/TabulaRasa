# Allocation and recovery

The shared record lives in GitHub issues, PRs, reviews and versioned contracts. Private session history and local checkouts are disposable. No autonomous claim service is installed. Simultaneous comments can race.

## One allocator

The owner names exactly one active coordinator on [#1](https://github.com/MonkeyElite/TabulaRasa/issues/1). Handovers require an explicit stop, lease reconciliation and a named successor there. Workers propose availability. Only the current coordinator serially grants or renews leases after checking the tracker, open PRs, main CI, dependencies, other leases and overlapping files. If grants conflict, both workers stop until resolution is recorded.

Append the following record to the task, with all times in UTC. Assign the issue where supported. Record a safe task reference, never a credential or private prompt.

```text
lease ID | state | worker + GitHub actor | coordinator | reviewer
issued | last heartbeat | expires | provider task reference
issue | prerequisites + merged SHAs | owned paths | shared contract version
branch | starting main SHA | latest pushed SHA | PR | checks/evidence | next step
```

Start with a two-hour lease and a heartbeat every 30 minutes or at handoff. Shorten to provider limits. Only an explicit renewal extends expiry. At expiry stop writes, preserve work and contact the coordinator.

## Work loop

1. Read current main, tracker and issue. Check out the exact recorded base in a new workspace. Stop on unexpected edits, a pause, a stale base or missing dependencies. Confirm the lease before writing.
2. Keep one task and one feature branch per implementer. Start with up to four lanes. Research/performance (#4), simulation/evolution (#5), persistence (#6) and gameplay (#7) can overlap. Rotate reviews one lane forward each round subject to [eligibility](REVIEW.md).
3. Agree contested contracts in the relevant issues, then commit the minimal interface in one reviewed PR first. Serialize Runner output (#4/#9), session and mapper (#4/#6/#8), event/resource IDs (#8/#11), client fixture (#7/#10), solution, lockfiles and shared fixtures. Pause affected workers when a contract moves. Independent paths can continue.
4. Implement only leased scope. Test, push only the task branch, verify its remote SHA, update the lease and open or refresh the PR. Request a separate review. Resolve findings with commits and fresh tests. Renew approval after every reviewable change.
5. The coordinator checks actual merge gates, merges only ordinary eligible PRs via the [review process](REVIEW.md), and records merge SHA and main run. Confirm main CI for that SHA before closing, releasing paths and removing `blocked` from eligible dependents. Take the next task only on a new lease.

## Interruptions

- **Stop** — The owner adds `campaign:paused` to #1 and records the reason. Check before each dispatch, write, renewal and merge. Stop new work, turn off pending campaign auto-merges if authorized and cancel only the identified campaign sessions in the provider. Confirm termination. Preserve branches, evidence and unrelated runs. A label alone cannot stop a running process.
- **Stale lease** — Check last heartbeat, remote head, PR, task status and outstanding local work. Contact the worker. Confirm stop or revoke its ability to write through the owner before reallocating. Append expired/revoked, reason, timestamp, preserved SHA and successor lease. Never overwrite an unknown tip.
- **Resume** — In a clean workspace fetch the recorded branch, compare its tip with the last acknowledged SHA and inspect newer commits. Reconcile deviations before continuing. Restore from the last pushed revision, issue record and PR, rerun preflight and affected tests, then record the new task ID. Escalate unpushed work to its holder.
- **Failures** — Allow one initial attempt and at most two retries for transient errors with backoff. Check for an existing result before retrying any write or dispatch. Stop immediately on authorization, safety or identity failures. Record repeated failures, release or freeze the lease and escalate. Red main freezes merges and dependent releases. Investigate the offending SHA and use a reviewed repair or revert PR.
- **Rollback** — On a new branch from current main use `git revert <squash-or-single-commit-sha>` or, after checking parent order, `git revert -m 1 <merge-sha>`. Review and test the resulting PR, retaining all safeguards. For rebased series identify and revert the relevant commits newest first. Never rewrite main. A revert cannot undo data changes, settings, credentials, deployments or infrastructure. Those need separate owner action outside this campaign.
