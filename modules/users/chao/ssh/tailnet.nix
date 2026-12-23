{ config, data, ... }:

{
  programs.ssh.settings."* !*.*" = {
    HostName = "%h.${data.tailnet}";
    User = config.home.username;
  };
}
