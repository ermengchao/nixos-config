{
  mgr.show_hidden = true;

  open.prepend_rules = [ { url = "*.bin"; use = [ "edit-binary" "reveal" ]; } ];
  opener.edit-binary = [ { run = "\${EDITOR:-vi} -b %s"; desc = "$EDITOR -b"; for = "unix"; block = true; } ];

  plugin = {
    prepend_fetchers = [ { url = "*"; run = "git"; group = "git"; } { url = "*/"; run = "git"; group = "git"; } ];
    prepend_previewers = [
      { url = "*.csv"; run = "piper -- bat -p --color=always \"$1\""; }
      { url = "*.md"; run = "piper -- CLICOLOR_FORCE=1 glow -w=$w -s=dark \"$1\""; }
      { url = "*.tar*"; run = "piper --format=url -- tar tf \"$1\""; }
      { mime = "application/sqlite3"; run = "piper -- sqlite3 \"$1\" \".schema --indent\""; }
    ];
  };
}
