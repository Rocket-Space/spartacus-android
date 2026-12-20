#!/usr/bin/env python3
"""Set a deterministic Android version in Godot project/export preset files."""
from __future__ import annotations
import re
import sys
from pathlib import Path

if len(sys.argv) != 3:
    raise SystemExit("usage: set_android_version.py VERSION VERSION_CODE")
version, code = sys.argv[1], sys.argv[2]
if not re.fullmatch(r"[0-9A-Za-z][0-9A-Za-z.+_-]{0,63}", version):
    raise SystemExit(f"Invalid version string: {version!r}")
if not code.isdecimal() or int(code) < 1:
    raise SystemExit(f"Invalid Android version code: {code!r}")

def replace_exactly(path: str, pattern: str, replacement: str) -> None:
    file = Path(path)
    text = file.read_text(encoding="utf-8")
    updated, count = re.subn(pattern, lambda _: replacement, text, count=1, flags=re.MULTILINE)
    if count != 1:
        raise SystemExit(f"{path}: expected exactly one matching setting for {pattern!r}, found {count}")
    file.write_text(updated, encoding="utf-8")

replace_exactly("project.godot", r'^config/version=.*$', f'config/version="{version}"')
replace_exactly("export_presets.cfg", r'^version/code=.*$', f'version/code={code}')
replace_exactly("export_presets.cfg", r'^version/name=.*$', f'version/name="{version}"')
print(f"Building version {version} (versionCode {code})")
