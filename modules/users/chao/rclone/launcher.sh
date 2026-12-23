set -euo pipefail

# Explicit alternate profiles bypass the managed remote environment.
if [ -n "${RCLONE_CONFIG:-}" ]; then
  exec "@rclone@" "$@"
fi
for argument in "$@"; do
  case "$argument" in
    --config|--config=*) exec "@rclone@" "$@" ;;
  esac
done

export RCLONE_CONFIG=@defaultConfig@
export RCLONE_CONFIG_ICLOUD_TYPE=iclouddrive
export RCLONE_CONFIG_R2_TYPE=s3
export RCLONE_CONFIG_R2_PROVIDER=Cloudflare
export RCLONE_CONFIG_R2_ACL=private

# These operations need only public metadata, not credentials.
for argument in "$@"; do
  case "$argument" in
    --help|-h|--version) exec "@rclone@" "$@" ;;
  esac
done
case "${1:-}" in
  ''|help|version|listremotes|completion|genautocomplete|obscure)
    exec "@rclone@" "$@" ;;
  config)
    case "${2:-}" in
      file|paths|providers|redacted) exec "@rclone@" "$@" ;;
    esac
    ;;
esac

# rclone owns the writable config (including iCloud session/trust state).
# Never replace an existing file or refresh token during activation or login.
umask 077
"@mkdir@" -p -- "$("@dirname@" "$RCLONE_CONFIG")"
if [ ! -e "$RCLONE_CONFIG" ]; then
  (set -o noclobber; : > "$RCLONE_CONFIG") 2>/dev/null || test -f "$RCLONE_CONFIG"
fi

@credentials@
