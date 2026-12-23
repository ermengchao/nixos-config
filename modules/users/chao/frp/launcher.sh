set -euo pipefail

# Explicit configs and informational commands keep the upstream behavior.
for argument in "$@"; do
  case "$argument" in
    --help|-h|--version|-v|--config|--config=*|-c|-c?*)
      exec "@executable@" "$@"
      ;;
  esac
done

if [ "@role@" = client ]; then
  exec "@executable@" -c @config@ "$@"
fi

: "${XDG_RUNTIME_DIR:?frps requires XDG_RUNTIME_DIR for its private runtime configuration}"
umask 077
runtime_directory=$("@mktemp@" -d "$XDG_RUNTIME_DIR/frps.XXXXXXXX")
cleanup() { "@rm@" -rf -- "$runtime_directory"; }
trap cleanup EXIT

"@python@" @renderer@ @config@ @passwordFile@ "$runtime_directory/frps.json"
"@executable@" -c "$runtime_directory/frps.json" "$@" &
child_pid=$!
trap 'kill -TERM "$child_pid" 2>/dev/null || true; wait "$child_pid" 2>/dev/null || true; exit 143' TERM
trap 'kill -INT "$child_pid" 2>/dev/null || true; wait "$child_pid" 2>/dev/null || true; exit 130' INT
wait "$child_pid"
