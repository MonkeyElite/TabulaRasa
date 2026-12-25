#!/usr/bin/env bash
# Read-only local checks by default. Keep credential and remote URL output private.
set -euo pipefail
cd "$(dirname "$0")/../.."
fail() { echo "BLOCKED: $*" >&2; exit 1; }
(( $# <= 1 )) || fail "usage: preflight.sh [--remote|--gates]"
case "${1:-}" in
  ""|--remote|--gates) ;;
  *) fail "usage: preflight.sh [--remote|--gates]" ;;
esac
for tool in git dotnet node npm pwsh python3; do
  command -v "$tool" >/dev/null || fail "missing $tool"
done
test -f TabulaRasa/TabulaRasa.sln && test -f TabulaRasa/TabulaRasa.Web/package-lock.json ||
  fail "expected solution and web lockfile"
sdk=$(dotnet --version)
node_major=$(node -p 'process.versions.node.split(".")[0]')
head=$(git rev-parse HEAD)
npm_version=$(npm -v)
ps_version=$(pwsh -NoProfile --version)
[[ $ps_version == "PowerShell 7."* ]] || fail "use PowerShell 7"
echo "HEAD $head, .NET $sdk, Node $(node -v), npm $npm_version, $ps_version"
[[ $sdk == 10.* && $node_major -ge 20 ]] || fail "use SDK 10 and Node 20+ (prefer supported LTS)"
if [[ -n $(git status --porcelain) ]]; then echo "Local changes present. Isolate work before starting."; fi
python3 - <<'PY'
import os
for key, value in os.environ.items():
    if value.strip() and any(k in key.upper() for k in
            ('CONNECTIONSTRING', 'CONNSTR', 'SIMULATIONDATABASE', 'DATABASE_URL')):
        raise SystemExit("BLOCKED: database configuration present. Use a clean environment.")
PY
[[ -n ${1:-} ]] || exit 0
for tool in gh jq; do command -v "$tool" >/dev/null || fail "missing $tool"; done
repo=MonkeyElite/TabulaRasa
case "$(git remote get-url origin)" in
  "https://github.com/$repo"|"https://github.com/$repo.git"|"git@github.com:$repo.git") ;;
  *) fail "check origin for $repo" ;;
esac
GIT_TERMINAL_PROMPT=0 git ls-remote --exit-code origin refs/heads/main 2>/dev/null || fail "cannot read main"
gh api "repos/$repo" --jq '{default_branch,permissions,allow_auto_merge}' 2>/dev/null || fail "GitHub repository API unavailable"
gh api user --jq '.login' 2>/dev/null || echo "No user endpoint. Verify App metadata and PR authorship."
rules=$(gh api "repos/$repo/rules/branches/main" 2>/dev/null) || fail "cannot inspect rules"
jq 'map({ruleset_id,type,parameters})' <<<"$rules"
if [[ $1 == --gates ]]; then
  jq -e '
    any(.[]; .type=="deletion") and any(.[]; .type=="non_fast_forward") and
    any(.[]; .type=="pull_request" and (.parameters |
      .required_approving_review_count >= 1 and .dismiss_stale_reviews_on_push and
      .require_last_push_approval and .required_review_thread_resolution)) and
    any(.[]; .type=="required_status_checks" and (.parameters |
      .strict_required_status_checks_policy and
      any(.required_status_checks[]; .context=="build-test-coverage" and .integration_id==15368)))
  ' <<<"$rules" >/dev/null || fail "missing required main rules, see docs/agents/SETTINGS.md"
  echo "Rule fields present. Separately check bypasses, identities, tracker pause, actual PR and main CI."
fi
