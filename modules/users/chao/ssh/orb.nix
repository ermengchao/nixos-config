{ config, lib, pkgs, data, ... }:

{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    programs.ssh.settings."orb" = lib.hm.dag.entryBefore [ "apne*-*" "* !*.*" ] {
      HostName = "127.0.0.1";
      Port = data.ports.orbstack.ssh;
      User = config.home.username;
      IdentityFile = "~/.orbstack/ssh/id_ed25519";
      UserKnownHostsFile = "~/.orbstack/ssh/known_hosts";
      ProxyCommand = "'/Applications/OrbStack.app/Contents/Frameworks/OrbStack Helper.app/Contents/MacOS/OrbStack Helper' ssh-proxy-fdpass 501";
      ProxyUseFdpass = true;
    };
  };
}
