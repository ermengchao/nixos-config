set -euo pipefail

if [ -n "${OP_SERVICE_ACCOUNT_TOKEN:-}" ] || [ -n "${OP_SESSION:-}" ]; then
  export GH_TOKEN='op://Development/GitHub Personal Access Token/token'
  exec "@op@" run --no-masking -- "@gh@" auth git-credential "$@"
fi

exec "@op@" plugin run -- "@gh@" auth git-credential "$@"
