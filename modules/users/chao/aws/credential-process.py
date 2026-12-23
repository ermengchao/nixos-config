"""Return credentials to the AWS SDK without embedding values in Nix outputs."""

import argparse
import json
from pathlib import Path
import subprocess
import sys


def read_secret(source, op=None):
    if op:
        value = subprocess.run(
            [op, "read", source], capture_output=True, check=True
        ).stdout.decode("utf-8")
    else:
        value = Path(source).read_bytes().decode("utf-8")
    value = value.removesuffix("\n")
    if not value or any(character in value for character in "\r\n\x00"):
        raise ValueError("credential must be a nonempty single line")
    return value


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--op")
    parser.add_argument("access_key_id")
    parser.add_argument("secret_access_key")
    args = parser.parse_args()
    credentials = {
        "Version": 1,
        "AccessKeyId": read_secret(args.access_key_id, args.op),
        "SecretAccessKey": read_secret(args.secret_access_key, args.op),
    }
    print(json.dumps(credentials))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.SubprocessError):
        print("aws: unable to read credentials; check opnix or 1Password access", file=sys.stderr)
        sys.exit(1)
