"""Apply managed defaults without losing Codex's saved trust and TUI settings."""

import os
from pathlib import Path
import sys
import tempfile

import tomlkit


def sync_config(source, target):
    managed = tomlkit.parse(source.read_text())
    current = tomlkit.parse(target.read_text()) if target.exists() else tomlkit.document()
    # Nix owns explicitly configured top-level keys; Codex owns the rest,
    # including the projects table containing interactive trust decisions.
    for key, value in managed.items():
        current[key] = value

    target.parent.mkdir(parents=True, exist_ok=True)
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w", dir=target.parent, prefix=".config.toml-", delete=False
        ) as output:
            temporary = Path(output.name)
            output.write(tomlkit.dumps(current))
        # Replace the link itself, never its read-only /nix/store target.
        os.replace(temporary, target)
    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)


if __name__ == "__main__":
    sync_config(Path(sys.argv[1]), Path(sys.argv[2]))
