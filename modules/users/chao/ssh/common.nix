{ ... }:

{
  programs.ssh.settings."*" = {
    IdentityAgent = "SSH_AUTH_SOCK";
    ServerAliveInterval = 60;
    ServerAliveCountMax = 3;
    TCPKeepAlive = true;
    SendEnv = [
      "LANG"
      "LC_*"
      "IS_DARK_MODE"
      "COLORTERM"
      "TERM_PROGRAM"
      "TERM_PROGRAM_VERSION"
    ];
    SetEnv.TERM = "xterm-256color";
  };
}
