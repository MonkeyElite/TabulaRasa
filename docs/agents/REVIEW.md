# Review and merge

**Bootstrap #2 stays open for owner inspection.** No bootstrap auto-merge. The owner is also the PR author and cannot supply its independent approval.

## Reviewer

1. Check permission and independence. A separate person or eligible authorized reviewer with write access must control the reviewing session and credentials. Exclude authors, implementers, the latest pusher and anyone who edited the solution. A reviewer who makes changes hands approval to another independent reviewer. Never switch author credentials to approve.
2. Read the issue and inspect the actual diff from the recorded base to the remote head. Check related tests, contracts, regressions, negative cases, data safety, skipped tests, evidence and rollback. Validate output from a disposable checkout without privileged credentials. Never run untrusted code with review credentials.
3. Request changes with a reproduction or missing evidence. The author addresses findings and reruns checks. Resolve threads with evidence. Approve only the current head through GitHub. A comment, AI summary, review request or completed provider task is insufficient evidence of approval.
4. Governance, CI, authentication, deployment, migrations and gate configuration require explicit owner involvement and separate scrutiny. No eligible independent code owner was available at bootstrap. Path protection is procedural until the owner configures verified CODEOWNERS and enforced owner review.

## Coordinator

Set `N` to the PR number and run from this repository.

```bash
scripts/agents/preflight.sh --gates
gh pr view "$N" --json author,headRefOid,baseRefName,isDraft,reviewDecision,mergeStateStatus,autoMergeRequest,statusCheckRollup
gh api --paginate "repos/MonkeyElite/TabulaRasa/pulls/$N/reviews" --jq '.[] | [.user.login,.state,.commit_id]'
gh pr checks "$N" --required
```

Verify the reviewer’s effective permission, latest non-dismissed approval on that exact head, latest pusher, resolved conversations, active protections without bypass, current main base, check source and actual tested revision. Require GitHub's `APPROVED` decision and clean eligibility. Read job steps and logs for failures, skipped or missing work. A clean merge state with zero required reviews or checks is insufficient. Verify security results, owner pause and lease again. Fail closed on ambiguity.

After verified gates and identity separation, the owner may allow GitHub native auto-merge for ordinary PRs. Otherwise the designated coordinator can use the normal GitHub merge button or `gh pr merge "$N" --squash --match-head-commit "$REVIEWED_SHA"` with the verified SHA if squash is still permitted. Stop if anything changes. Never use an admin override. Recheck main CI and update dependent issues as described in [coordination](COORDINATION.md).
