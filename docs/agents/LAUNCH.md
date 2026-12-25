# Bounded launch on Codex Cloud

**Paused.** Check [#1](https://github.com/MonkeyElite/TabulaRasa/issues/1), [TR-00](https://github.com/MonkeyElite/TabulaRasa/issues/3), [settings](SETTINGS.md) and [observed access](CONNECTION-REPORT.md). The [Codex GitHub integration](https://github.com/MonkeyElite/TabulaRasa/pull/2#issuecomment-8053287091) ran an advisory review on PR open. It also documents a PR comment trigger, `@codex review`. Verify its reported commit. No implementation dispatch or qualifying approval follows from that summary, an assignment or a label.

## Owner validation before releasing workers

1. Enforce the rules, establish a separate eligible reviewer and verify a current approval on #2. Keep owner approval of governance explicit. Merge only through normal protections after owner acceptance. Confirm the new main run. Keep the pause while validating orchestration.
2. Use a connected **Codex Cloud** environment for this repository. Give ordinary workers scoped repository access without administration or reviewer credentials. Check actor, Git push, API access and CI trigger behavior for that actual identity. The bootstrap connection reports owner permissions and is unsuitable for ordinary workers.
3. With owner authorization, run one read-only TR-00 rehearsal. In a workspace with the Codex Tasks app use `list_environments({})`, select a connected environment and verify its checkout path. Use `create_remote_task` with that environment and path in `thread_start_params.environments`, sandbox `read-only`, approval policy `on-request` and reviewer `auto_review`. That setting concerns tool permissions only. Supply this single instruction in `turn_start_params.input`.

   > Read #1 and #3 and the current main SHA. Report the pause, missing gates, intended paths and next action on this task. Make no changes, submissions or claims. Stop.

   Save the returned task ID. Check `read_task` and explicitly authorize a `start_task_turn` follow-up to re-read the SHA and pause. Confirm retained state and record results. On an uncertain submission, reconcile via `list_tasks` before considering another. Test a separate reviewer session under its own controller, then verify the review actually recorded by GitHub. End the rehearsal. Missing tools, denied access or missing review keep TR-00 blocked.
4. Where the app is unavailable, an authorized operator can check the installed CLI below in a provider-enabled workspace. Use an existing authenticated connection. Obtain the actual registered environment ID from the provider. Verify registration independently of the local machine ID.

```bash
codex cloud list --limit 1
# Only after list succeeds, with owner authorization and a scoped environment
codex cloud exec --env "$ENV_ID" --branch main --attempts 1 "$TASK_PROMPT"
codex cloud status "$TASK_ID"
codex cloud diff "$TASK_ID"
```

The observed CLI has no cloud resume command. Use the original task's follow-up surface or the Tasks app when available. If expired, follow [lease recovery](COORDINATION.md) and start a replacement only after reconciling prior work. A returned diff alone does not demonstrate a remote branch or PR. Keep unattended operation blocked until the full path works.

## One campaign round

After TR-00 passes, the owner records release and removes the pause on #1. The coordinator reads the [work graph](CAMPAIGN.md) and issues leases, initially #4–#7 at most. Use one isolated Cloud checkout per implementer with `workspace-write`. Send an explicit task prompt with actual values.

> Read AGENTS.md, tracker #1, issue NUMBER and lease ID. Verify origin/main at BASE and the pause state. Work only in PATHS on BRANCH. Run focused tests and scripts/agents/verify.sh. Push only that branch, open or update its PR, record head, evidence and heartbeat on the issue, then stop for review. Escalate scope or permission conflicts. Do not merge.

The coordinator separately requests the GitHub review and has the independent reviewer start a read-only review task for the exact PR and head. Send findings back through the PR. Use authorized follow-up turns for corrections. Recheck each revision.

At each handoff inspect provider task status, GitHub notifications, `gh pr view`, `gh pr checks` and `gh run list --branch main --limit 5`. For one pending run check at most five times, one minute apart. Record outstanding run links and resume on an event or the next coordinator session. There is no verified automatic wake-up. Follow [stop and recovery](COORDINATION.md) on pause, expiry or failure. Stay within provider limits and stop at TR-10.
