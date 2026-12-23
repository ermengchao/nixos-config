final: prev:

let
  caddyWithCredentials = final.writeShellScript "caddy-with-credentials" ''
    set -euo pipefail
    case "''${1:-}" in
      run|reload)
        : "''${CREDENTIALS_DIRECTORY:?Start Caddy through its systemd service}"
        CADDY_VMESS_PATH=$(< "$CREDENTIALS_DIRECTORY/vmessPath")
        : "''${CADDY_VMESS_PATH:?The VMess path credential is empty}"
        export CADDY_VMESS_PATH
        ;;
    esac
    exec ${final.lib.getExe prev.caddy} "$@"
  '';
in
{
  caddy-with-credentials = final.symlinkJoin {
    name = "caddy-with-credentials";
    paths = [ prev.caddy ];
    postBuild = ''
      rm "$out/bin/caddy"
      ln -s ${caddyWithCredentials} "$out/bin/caddy"
    '';
    meta.mainProgram = "caddy";
  };
}
