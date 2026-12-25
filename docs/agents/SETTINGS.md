# Main protection · owner action required

On 2026-12-25 the authenticated repository profile reported administrator rights for MonkeyElite. The integration could read [ruleset 30467700](https://github.com/MonkeyElite/TabulaRasa/rules/30467700) and effective rules. Its scoped PUT returned **HTTP 403, Resource not accessible by integration**. A fresh GET matched the pre-write export. Classic branch protection and default workflow permissions endpoints also returned 403. No settings changed. This records the rules visible through the ruleset API only.

## Sanitized before and after

| Setting | Before and observed after | Prepared target |
| --- | --- | --- |
| Ruleset | default, active, branch, ~DEFAULT_BRANCH (main), no exclusions | Preserve |
| Bypass actors / current user bypass | Empty / never | Preserve |
| Restrict deletions and block force pushes | Both on | Preserve |
| PR required / approval count | Yes / **0** | Yes / at least **1** independent |
| Dismiss stale approvals / approval of latest push / resolve threads | All off | All on |
| Code owner review / required reviewers | Off / empty | Pending verified owners |
| Extra approval for unattributed changes | On | Preserve |
| Required checks | **Empty** | `build-test-coverage` from GitHub Actions (app 15368) |
| Strict up-to-date / exempt creation | On / on | Preserve |
| Merge methods | Merge, squash, rebase | Preserve |
| Repository auto-merge / PR #2 auto-merge / queue | Off / off / no queue rule | Keep off |

Strict mode with an empty list supplies **no required CI gate**. [Run 51708642718](https://github.com/MonkeyElite/TabulaRasa/actions/runs/51708642718) on a main-targeting PR established the exact check name, source and trigger. Keep existing security analysis enabled. No merge queue was tested.

## Owner procedure

1. Open [Settings → Rules → Rulesets](https://github.com/MonkeyElite/TabulaRasa/settings/rules) and edit **default**. Compare live rules with the table first. Preserve stricter settings, all existing checks, target, creation policy, allowed merge methods, no bypass and active enforcement.
2. Under **Require a pull request before merging**, set required approvals to at least 1, dismiss stale approvals, require approval of the most recent reviewable push and require conversation resolution. Retain the extra approval for unattributed changes.
3. Under **Require status checks to pass** add **build-test-coverage**. Select **GitHub Actions** as the expected source and keep **Require branches to be up to date before merging**. If the source picker requires it, save the check then edit again to bind the app. If the check has aged out, rerun the real PR workflow and verify its source first. Leave launch blocked until read-back confirms the binding. Save the active ruleset.
4. Leave [Settings → General → Pull Requests → Allow auto-merge](https://github.com/MonkeyElite/TabulaRasa/settings) off. Arrange a genuine independent write-eligible reviewer through [Collaborators](https://github.com/MonkeyElite/TabulaRasa/settings/access). The only listed collaborator was the author. Do not approve as the author. For ordinary work separate least-privilege implementation, reviewer and administrative identities. After confirming eligible owners, protect sensitive paths through a separately reviewed CODEOWNERS change and required code-owner reviews. Until then enforce those restrictions manually.
5. Run the following in a reviewed checkout and inspect the actual PR as in [REVIEW.md](REVIEW.md). Verify zero bypass actors and check the returned approval and integration fields. Do not use a destructive negative test.

```bash
gh api repos/MonkeyElite/TabulaRasa/rulesets/30467700 --jq '{enforcement,conditions,bypass_actors,rules}'
scripts/agents/preflight.sh --gates
gh pr view 2 --json headRefOid,reviewDecision,mergeStateStatus,autoMergeRequest,statusCheckRollup
```

## GitHub behavior checked

Checked the official [GitHub Docs source](https://github.com/github/docs/tree/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/content) for the pages below and the [trigger exceptions](https://github.com/github/docs/blob/4810584fb4e8cbac9a162cda0bdcad0b35de0dea/data/reusables/actions/actions-do-not-trigger-workflows.md). Direct docs.github.com access was blocked from this environment.

- [GITHUB_TOKEN](https://docs.github.com/en/actions/concepts/security/github_token) is job-scoped. Most resulting events are suppressed. Where supported, PR opened, synchronize and reopened events can instead require workflow approval. Use an authorized scoped user/App path and verify real runs for each identity.
- [Reviewing changes](https://docs.github.com/en/pull-requests/how-tos/review-pull-requests/reviewing-proposed-changes-in-a-pull-request) distinguishes comments, approval and requests for changes. Validate recorded results against [ruleset requirements](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets) including freshness, source and strict checks.
- [Managing auto-merge](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-auto-merge-for-pull-requests-in-your-repository) separates repository permission from per-PR enablement. Only consider it for ordinary work after effective gates and independent identities are proven.
