#!/usr/bin/env bash
# Run in a disposable task checkout. npm ci replaces node_modules.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."
scripts/agents/preflight.sh
mkdir -p TestResults
out=$(mktemp -d "$PWD/TestResults/verify.XXXXXXXX")
echo "Results: $out"
git rev-parse HEAD > "$out/HEAD"
printf 'step\texit\n' > "$out/status.tsv"
export Storage__ApplyMigrationsOnStartup=false ConnectionStrings__SimulationDatabase=''
export NEXT_TELEMETRY_DISABLED=1
# Keep diagnostics local. Strip authenticated URLs, query strings and credential headers.
run_step() {
  local name=$1 rc=0
  shift
  echo "Running $name"
  "$@" 2>&1 | sed -E \
    -e 's#(https?://)[^/[:space:]]+@#\1[redacted]@#g' \
    -e 's#(https?://[^?[:space:]]+)\?[^[:space:]]+#\1?[redacted]#g' \
    -e '/(authorization|password|token|connectionstring|secret)[[:space:]]*[:=]/Id' \
    > "$out/$name.log" || rc=$?
  printf '%s\t%s\n' "$name" "$rc" >> "$out/status.tsv"
  if ((rc)); then echo "FAILED $name ($rc), inspect $out/$name.log locally" >&2; exit "$rc"; fi
}
sln=TabulaRasa/TabulaRasa.sln
web=TabulaRasa/TabulaRasa.Web
run_step restore dotnet restore "$sln"
run_step build dotnet build "$sln" --configuration Release --no-restore
run_step coverage dotnet test "$sln" --no-build --configuration Release \
  --collect:"XPlat Code Coverage" --logger trx --results-directory "$out/dotnet"
run_step gate pwsh -NoProfile -File .github/scripts/summarize-dotnet-coverage.ps1 \
  -CoverageRoot "$out/dotnet" -MinimumLineCoverage 60 -BadgePath "$out/coverage.svg" \
  -SummaryPath "$out/coverage-summary.md"
(
  cd "$web"
  run_step install npm ci
  run_step vitest npm test
  cp coverage/coverage-summary.json "$out/"
  run_step web-build npm run build
)
run_step web-summary pwsh -NoProfile -File .github/scripts/summarize-vitest-coverage.ps1 \
  -CoverageSummaryPath "$out/coverage-summary.json" -SummaryPath "$out/frontend-coverage-summary.md"
cat "$out/coverage-summary.md" "$out/frontend-coverage-summary.md"
echo "Completed. Inspect TRX and Vitest counts, skips and warnings before reporting."
