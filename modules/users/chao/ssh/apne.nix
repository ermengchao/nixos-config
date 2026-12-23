{ config, lib, data, ... }:

{
  programs.ssh.settings."apne*-*" = lib.hm.dag.entryBefore [ "* !*.*" ] {
    HostName = "%h.${data.domains.proxy}";
    User = config.home.username;
  };
}
