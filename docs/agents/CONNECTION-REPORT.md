# Bootstrap record · 25 December 2026

**BLOCKED.** The bootstrap [PR #2](https://github.com/MonkeyElite/TabulaRasa/pull/2) is open for owner inspection. Keep [#1](https://github.com/MonkeyElite/TabulaRasa/issues/1) paused. No implementation workers launched. See [settings](SETTINGS.md) and [launch prerequisites](LAUNCH.md).

## Scope and recovery

Clean local branch `work`, fetched `origin/main` and remote main agreed on `e2430941ac9a8ac58fa1052d156611a37a3bad6b`. This is the immutable recovery point. Use a fresh checkout at that SHA for comparison. No existing bootstrap branch, open issues, open PRs, milestone or AGENTS.md was found. Read the README, Vault guide and milestone sequence, ProjectSummary, workflow, coverage scripts, Runner, API and relevant tests. No separate execution plan or chat export was available.

Branch `chore/agent-bootstrap-20261225` was created at that base. First pushed head `96b538dc5e6f835596d3ba903b4089e3e4adf4e4` matched `git ls-remote`. This committed record describes the first end-to-end run. Use the PR body and Checks tab for the final SHA and run after this report was committed. Revalidate on every push.

## Capability matrix

| Path | Result | Observation |
| --- | --- | --- |
| Read and fetch | PASS | Public HTTPS origin MonkeyElite/TabulaRasa, `git fetch origin main` and remote HEAD matched the recovery point |
| Authenticated actor | PASS | Connector and `gh api user` returned MonkeyElite. Repository reported pull, triage, push, maintain and admin. Actual operation grants differ below |
| Git write | PASS | New branch pushed over HTTPS and verified independently |
| PR create | PASS | Connector opened #2 against main as MonkeyElite, auto-merge null |
| PR update and conversation | PASS | Updated #2 description, verified read-back and [comment](https://github.com/MonkeyElite/TabulaRasa/pull/2#issuecomment-8053471110) by MonkeyElite |
| Issue create and update | PASS | [Milestone 1](https://github.com/MonkeyElite/TabulaRasa/milestone/1), tracker #1, tasks #3–#13, 17 native blocked-by links read back, four new labels and follow-ups #14–#15 |
| Runs, jobs, logs, artifacts and checks | PASS | Run and check APIs, job log and artifact ZIP retrieved below |
| Automatic Codex review | PASS | [Connector summary](https://github.com/MonkeyElite/TabulaRasa/pull/2#issuecomment-8053287091) recorded completed review of 96b538d on PR open. GitHub reviews list remained empty |
| Eligible reviewer request | BLOCKED | Only collaborator with access listed was the PR author. No eligible target, no request sent |
| Independent approval | NOT TESTED | No separate reviewer available. No review or approval recorded. No CODEOWNERS enforcement |
| Ruleset and repository read | PASS | Active default ruleset and effective main rules returned. Repository auto-merge off |
| Classic protection and workflow defaults | BLOCKED | Both administrative GETs returned HTTP 403 |
| Ruleset write | FAIL | PUT 30467700 returned HTTP 403. Identical read-back, 0 required approvals, no required checks |
| Red-check enforcement | NOT TESTED | No required test job to probe. Inspected rules only. No failure PR, main push or merge attempt |
| Cloud task discovery | BLOCKED | Codex CLI 0.172.0-alpha.2 exposes cloud exec, status, list and diff. `codex cloud list --limit 1` exited 1, HTTP 403 Domain forbidden on chatgpt.com, including retry. Tasks connector exposed attachment operations only |
| Implementation dispatch, independent reviewer task, persistence, resume | NOT TESTED | No registered target verified, task ID, follow-up, event listener or unattended continuation demonstrated |

The sole collaborator and PR author coincide. Distinct sessions would not establish independence. No repository administrator credential should be reused by an ordinary worker. A reviewer's implementation changes disqualify that reviewer from final approval.

## PR probe

[Run 51708642718](https://github.com/MonkeyElite/TabulaRasa/actions/runs/51708642718) was triggered by `pull_request` as MonkeyElite without a workflow-approval intervention. The check on the first head was [build-test-coverage, job 159847154374](https://github.com/MonkeyElite/TabulaRasa/actions/runs/51708642718/job/159847154374), GitHub Actions app 15368. Logs confirmed Contents read, checkout of test merge `0e7a2dc96df13c304c856d172ebb976423adf636`, Node 20.20.2 and npm 10.8.2. Both builds, 137 xUnit (0 skipped), 34 Vitest, summaries, gate and upload succeeded. [Artifact 17817857827](https://github.com/MonkeyElite/TabulaRasa/actions/runs/51708642718/artifacts/17817857827) was retrievable. CI .NET lines 81.32%, branches 73.63%. Frontend lines 36.61%, branches 58.36%. CodeQL and all three Analyze checks also succeeded.

GitHub reported CLEAN with no review decision and no reviews. This demonstrates the enforcement gap. Only this authenticated PR path was exercised. The underlying credential type was not independently identified. Workflow-created PRs and other actors require their own trigger checks.

## Reproducible local baseline

Clean detached worktree at the recovery SHA. Linux, .NET SDK 10.0.405, runtime 10.0.16, Node 24.22.3, npm 11.19.1, GitHub CLI 2.46.0 and workspace-local PowerShell 7.7.1 verified against its published release digest. No project dependency changes. [SDK support](https://builds.dotnet.microsoft.com/dotnet/release-metadata/10.0/releases.json) runs through November 2028. [Node 20 support](https://github.com/nodejs/Release/blob/main/schedule.json) ended in April 2026. Preserve CI parity until the separate [runtime review](https://github.com/MonkeyElite/TabulaRasa/issues/15).

Commands below ran from repository root unless in the web subshell. `out` was a fresh external directory. The web install used a writable cache. All commands in this corrected sequence exited 0.

```bash
out=/workspace/bootstrap/baseline
export Storage__ApplyMigrationsOnStartup=false ConnectionStrings__SimulationDatabase=''
export NEXT_TELEMETRY_DISABLED=1
dotnet restore TabulaRasa/TabulaRasa.sln
dotnet build TabulaRasa/TabulaRasa.sln --configuration Release --no-restore
dotnet test TabulaRasa/TabulaRasa.sln --configuration Release --no-build
dotnet test ./TabulaRasa/TabulaRasa.sln --no-build --configuration Release --collect:"XPlat Code Coverage" --logger trx --results-directory "$out/TestResults"
pwsh -NoProfile -File .github/scripts/summarize-dotnet-coverage.ps1 -CoverageRoot "$out/TestResults" -MinimumLineCoverage 60 -BadgePath "$out/coverage.svg" -SummaryPath "$out/coverage-summary.md"
(
  cd TabulaRasa/TabulaRasa.Web
  npm ci --cache /workspace/bootstrap/npm-cache
  npm test
  npm run build
)
pwsh -NoProfile -File .github/scripts/summarize-vitest-coverage.ps1 -CoverageSummaryPath TabulaRasa/TabulaRasa.Web/coverage/coverage-summary.json -SummaryPath "$out/frontend-coverage-summary.md"
```

| Local check | Result |
| --- | --- |
| Release restore and build | 0 errors. Two NU1903 warnings for transitive SSH.NET 2025.1.0 via Testcontainers.PostgreSql → Testcontainers, [#14](https://github.com/MonkeyElite/TabulaRasa/issues/14) |
| Plain then coverage xUnit | 137 passed, 0 failed, 0 skipped in each execution of the same suite |
| Coverlet gate | 16,260/19,996 lines (81.32%, minimum 60%), 3,922/5,316 branches (73.78%) |
| npm ci and production build | 220 packages, deprecation and install-script notices, successful Next 15.5.18 build |
| Vitest 2.1.8 | 34/34 passed across four files. 1,525/4,165 lines (36.61%), 286/490 branches (58.36%). No frontend minimum configured |

Local setup failures were separate from tests. The first npm ci exited 254 creating its default cache. Initial pwsh version check exited 134 with an unwritable cache. Workspace-local cache and XDG directories fixed both. One frontend summary invocation from the wrong relative directory exited 64. The root invocation above succeeded. Local logs, status, TRX, Cobertura, badge and summaries are under `$out` in the originating workspace. These machine paths are ephemeral. CI artifacts are linked on the PR.

## Bootstrap validation

- Fresh detached checkout of the first head plus the proposed scripts. `scripts/agents/verify.sh` exited 0, including all eight recorded stages, with matching counts and coverage. Results under `TestResults/verify.EYQUxpdy/` in that checkout. No weakening of the CI gate.
- `scripts/agents/preflight.sh --remote` exited 0. `--gates` exited 1 on missing protections. Invalid options, inherited database configuration and the existing coverage script pointed at an empty report directory each exited 1 as expected. No real test was changed. `actionlint .github/workflows/ci.yml` passed (1.7.12).
- No nonblank database settings detected in the checked environment. Inspected Program.cs, StorageOptions, null store and registry. `scripts/agents/api-smoke.py` exited 0 with isolated settings, blank database and migrations off. Loopback returned the expected in-memory session. No durable storage or migration was used.
- Headless Chromium 156.0.8078.79 exposed WebGL 1 and 2 through ANGLE SwiftShader. No /dev/dri device. Godot 4.7.2 present, Unity editor not found on PATH. Interactive GPU performance, engine trial and human playability are untested.
