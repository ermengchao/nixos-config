{ lib, ... }:

{
  # Host keys, authorized-key locations and the SFTP executable are managed by NixOS.
  services.openssh = {
    enable = lib.mkDefault true;
    settings = {
      AddressFamily = "any";
      SyslogFacility = "AUTH";
      LogLevel = "INFO";

      LoginGraceTime = "2m";
      PermitRootLogin = "prohibit-password";
      StrictModes = true;
      MaxAuthTries = 6;
      MaxSessions = 10;
      MaxStartups = "10:30:100";

      PubkeyAuthentication = true;
      PasswordAuthentication = false;
      PermitEmptyPasswords = false;
      KbdInteractiveAuthentication = false;
      UsePAM = true;

      AllowAgentForwarding = true;
      AllowTcpForwarding = true;
      GatewayPorts = "no";
      X11Forwarding = false;
      X11UseLocalhost = true;
      PermitTTY = true;
      PrintMotd = true;
      PrintLastLog = true;
      TCPKeepAlive = true;
      PermitUserEnvironment = false;
      Compression = "delayed";
      ClientAliveInterval = 0;
      ClientAliveCountMax = 3;
      UseDns = false;
      PermitTunnel = "no";

      AcceptEnv = [
        "LANG"
        "LC_*"
        "IS_DARK_MODE"
        "COLORTERM"
        "TERM_PROGRAM"
        "TERM_PROGRAM_VERSION"
        "TERM"
      ];

      # Keep the repository's existing key-exchange policy.
      KexAlgorithms = [ "sntrup761x25519-sha512" "mlkem768x25519-sha256" ];
    };
  };
}
