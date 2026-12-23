"""Materialize a Podman env-file from runtime secret paths; never log values."""

import json
import os
from pathlib import Path
import re
import sys
import tempfile


def render(manifest, destination):
    values = []
    for key, source in json.loads(Path(manifest).read_text()).items():
        if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", key):
            raise ValueError("invalid environment variable name")
        value = Path(source).read_text().removesuffix("\n")
        if not value or any(char in value for char in "\r\n\x00"):
            raise ValueError("secrets must be nonempty single-line values")
        values.append(f"{key}={value}\n")

    target = Path(destination)
    target.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    target.parent.chmod(0o700)
    fd, temporary = tempfile.mkstemp(prefix=".env-", dir=target.parent)
    try:
        with os.fdopen(fd, "w") as stream:
            stream.writelines(values)
        os.replace(temporary, target)
    finally:
        Path(temporary).unlink(missing_ok=True)


if __name__ == "__main__":
    try:
        render(*sys.argv[1:])
    except (OSError, ValueError, TypeError):
        print("podman: unable to prepare credentials; check opnix and secret files", file=sys.stderr)
        sys.exit(1)
