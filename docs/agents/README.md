# Working on the settlement

[Tracker #1](https://github.com/MonkeyElite/TabulaRasa/issues/1) · [Milestone](https://github.com/MonkeyElite/TabulaRasa/milestone/1) · [Bootstrap PR](https://github.com/MonkeyElite/TabulaRasa/pull/2)

| Need | Read |
| --- | --- |
| What counts as a working settlement? | [Campaign, dependencies and evidence](CAMPAIGN.md) |
| Who has the task and how do I recover it? | [Coordination](COORDINATION.md) |
| Which approvals and checks count? | [Review](REVIEW.md) and [repository settings](SETTINGS.md) |
| What actually worked during bootstrap? | [Connection report](CONNECTION-REPORT.md) |
| How can the owner start or stop work? | [Launch](LAUNCH.md) |

## Local verification

Use a fresh Linux task checkout with Bash, Git, Python 3, .NET SDK 10, Node and npm, and PowerShell 7 (`pwsh`). Node 24 was tested locally. CI still uses Node 20 pending [#15](https://github.com/MonkeyElite/TabulaRasa/issues/15). Remote modes also need GitHub CLI and jq. Use a writable user cache for npm, NuGet and PowerShell. No privileged installs are required by the scripts.

```bash
scripts/agents/preflight.sh           # tools, checkout, inherited DB configuration
scripts/agents/preflight.sh --remote  # also read main, actor, permissions and rules
scripts/agents/preflight.sh --gates   # additionally fail on missing main rule fields
scripts/agents/verify.sh              # restore, Release, xUnit + gate, web tests + build
```

Local verification is independent of permission to merge. Each verification writes a fresh ignored `TestResults/verify.*/` with HEAD, per-step logs, exit codes in `status.tsv`, TRX, coverage and summaries. It stops on the first failure. Missing steps have no result. Check skips, warnings and any local diff. Inspect and redact diagnostics before sharing. `npm ci` replaces node_modules. Keep credentials out of build and test environments.

### API safety

Inspect `TabulaRasa/TabulaRasa.Api/Program.cs`, the project file, app settings and `Persistence/` on the tested revision. A nonblank SimulationDatabase selects PostgreSQL and startup migration defaults to true. Stop if storage selection has changed or any durable configuration could apply. Do not start the normal launch profile.

On the reviewed path, run `scripts/agents/api-smoke.py` after the Release build. It executes the DLL with an allowlisted child environment, empty temporary content root and home, non-Development environment, blank connection and migrations off. It bypasses launch settings and user secrets. The null store has `IsDurable=false`, so startup cannot enter the migration block even though the store constructs its own default options. The probe checks the distinctive in-memory pagination response on loopback and stops its child. Repeat isolation for any longer trial. Never probe a database to find out which one it is.
