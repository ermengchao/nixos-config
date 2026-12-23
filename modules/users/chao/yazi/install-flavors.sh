ya=$1
export GIT_TERMINAL_PROMPT=0

for package in yazi-rs/flavors:catppuccin-latte yazi-rs/flavors:catppuccin-mocha; do
  flavor="$YAZI_CONFIG_HOME/flavors/${package##*:}.yazi/flavor.toml"
  if [[ -f "$flavor" ]]; then
    continue
  fi

  if ! packages=$("$ya" pkg list); then
    printf 'Yazi flavor setup could not read package.toml.\n' >&2
    exit 0
  fi

  operation=add
  if awk -v package="$package" '
    /^Flavors:$/ { flavors = 1; next }
    flavors && $1 == package { found = 1 }
    END { exit !found }
  ' <<< "$packages"; then
    operation=upgrade
  fi

  if ! "$ya" pkg "$operation" "$package" || [[ ! -f "$flavor" ]]; then
    printf 'Yazi flavor setup could not install %s.\n' "$package" >&2
  fi
done
