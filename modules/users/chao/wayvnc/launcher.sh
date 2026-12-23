set -euo pipefail

# Explicit alternate configs and informational commands need no managed secret.
for argument in "$@"; do
  case "$argument" in
    --help|-h|--version|-V|--config|--config=*|-C|-C*)
      exec "@wayvnc@" "$@"
      ;;
  esac
done

: "${XDG_RUNTIME_DIR:?wayvnc requires a graphical user session with XDG_RUNTIME_DIR}"
password=$(< @secretPath@)
case "$password" in
  ''|*$'\n'*|*$'\r'*)
    echo "wayvnc: password must be a nonempty single line" >&2
    exit 1
    ;;
esac

umask 077
runtime_directory=$("@mktemp@" -d "$XDG_RUNTIME_DIR/wayvnc.XXXXXXXX")
cleanup() { "@rm@" -rf -- "$runtime_directory"; }
trap cleanup EXIT

"@cat@" @publicConfig@ > "$runtime_directory/config"
printf '\npassword=%s\n' "$password" >> "$runtime_directory/config"
unset password

"@wayvnc@" --config "$runtime_directory/config" "$@" &
child_pid=$!
trap 'kill -TERM "$child_pid" 2>/dev/null || true' TERM
trap 'kill -INT "$child_pid" 2>/dev/null || true' INT
wait "$child_pid"
