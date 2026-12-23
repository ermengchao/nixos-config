{ lib, isDarwin }:

{
  mgr.prepend_keymap = [
    { on = "M"; run = "plugin mount"; desc = "Mount point manager"; }
    { on = "f"; run = "plugin smart-filter"; desc = "Smart filter"; }
    { on = "l"; run = "plugin smart-enter"; desc = "Enter the child directory, or open the file"; }
    { on = "p"; run = "plugin smart-paste"; desc = "Paste into the hovered directory or CWD"; }
    {
      on = "x";
      for = "macos";
      run = [ "shell -- osascript -e 'set the clipboard to (POSIX file \"%s\" )'" "yank --cut" ];
      desc = "Yank selected files (cut)";
    }
    {
      on = "y";
      for = "macos";
      run = [ "shell -- osascript -e 'set the clipboard to (POSIX file \"%s\")'" "yank" ];
      desc = "Yank selected files (copy)";
    }
    {
      on = "x";
      for = "linux";
      run = [ "shell -- for path in %s; do echo \"file://$path\"; done | wl-copy -t text/uri-list" "yank --cut" ];
      desc = "Yank selected files (cut)";
    }
    {
      on = "y";
      for = "linux";
      run = [ "shell -- for path in %s; do echo \"file://$path\"; done | wl-copy -t text/uri-list" "yank" ];
      desc = "Yank selected files (copy)";
    }
    {
      on = "<Space>";
      for = "macos";
      run = "shell -- qlmanage -p %s";
      desc = "Preview selected files via QuickLook on macOS";
    }
    { on = "<Enter>"; for = "macos"; run = [ "toggle" "arrow 1" ]; desc = "Toggle the current selection state"; }
    { on = "!"; for = "unix"; run = "shell \"$SHELL\" --block"; desc = "Open $SHELL here"; }
    { on = "!"; for = "windows"; run = "shell \"powershell.exe\" --block"; desc = "Open PowerShell here"; }

    { on = [ "'" "s" ]; run = "linemode size"; desc = "Linemode: size"; }
    { on = [ "'" "p" ]; run = "linemode permissions"; desc = "Linemode: permissions"; }
    { on = [ "'" "b" ]; run = "linemode btime"; desc = "Linemode: btime"; }
    { on = [ "'" "m" ]; run = "linemode mtime"; desc = "Linemode: mtime"; }
    { on = [ "'" "o" ]; run = "linemode owner"; desc = "Linemode: owner"; }
    { on = [ "'" "n" ]; run = "linemode none"; desc = "Linemode: none"; }

    # The linemode shortcuts above use the apostrophe prefix.
    { on = [ "m" "s" ]; run = "noop"; }
    { on = [ "m" "p" ]; run = "noop"; }
    { on = [ "m" "b" ]; run = "noop"; }
    { on = [ "m" "m" ]; run = "noop"; }
    { on = [ "m" "o" ]; run = "noop"; }
    { on = [ "m" "n" ]; run = "noop"; }

    { on = [ "g" "l" ]; run = "cd ~/.local"; desc = "Go ~/.local"; }
  ] ++ lib.optionals isDarwin [
    {
      on = [ "g" "i" ];
      run = "cd '/Users/chao/Library/Mobile Documents/com~apple~CloudDocs'";
      desc = "Go to iCloud Drive";
    }
  ];
}
