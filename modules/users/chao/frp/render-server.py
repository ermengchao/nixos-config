"""Add the dashboard password to a private runtime frps configuration."""

import json
from pathlib import Path
import sys
import tomllib


def render(source, password_file, destination):
    settings = tomllib.loads(Path(source).read_text())
    password = Path(password_file).read_bytes().decode("utf-8").removesuffix("\n")
    if not password or any(character in password for character in "\r\n\x00"):
        raise ValueError("dashboard password must be a nonempty single line")
    settings.setdefault("webServer", {})["password"] = password
    # The launcher creates a private directory and sets umask 077 beforehand.
    with Path(destination).open("x") as stream:
        json.dump(settings, stream)
        stream.write("\n")


if __name__ == "__main__":
    try:
        render(*sys.argv[1:])
    except (OSError, ValueError, TypeError):
        print("frps: unable to prepare configuration; check opnix and the public config", file=sys.stderr)
        sys.exit(1)
