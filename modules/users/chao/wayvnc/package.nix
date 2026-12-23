{
  lib,
  coreutils,
  symlinkJoin,
  wayvnc,
  writeShellScript,
  secretPath,
  publicConfig,
}:

let
  launcher = writeShellScript "wayvnc-with-password" (
    lib.replaceStrings
      [
        "@wayvnc@"
        "@secretPath@"
        "@publicConfig@"
        "@mktemp@"
        "@cat@"
        "@rm@"
      ]
      [
        (lib.getExe wayvnc)
        (lib.escapeShellArg secretPath)
        (lib.escapeShellArg publicConfig)
        "${coreutils}/bin/mktemp"
        "${coreutils}/bin/cat"
        "${coreutils}/bin/rm"
      ]
      (builtins.readFile ./launcher.sh)
  );
in
symlinkJoin {
  name = "wayvnc-with-password";
  paths = [ wayvnc ];
  postBuild = ''
    rm "$out/bin/wayvnc"
    ln -s ${launcher} "$out/bin/wayvnc"
  '';
  meta.mainProgram = "wayvnc";
}
