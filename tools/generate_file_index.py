#!/usr/bin/env python3
"""Generate a deterministic inventory of tracked project files and resource assets."""
from __future__ import annotations
import csv, hashlib, mimetypes
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "INDEX_ARCHIVOS.csv"
RESOURCE_ROOT = ROOT / "recursos"
EXTENSIONS = {
    "image": {".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp", ".svg", ".tga", ".dds"},
    "video": {".mp4", ".mkv", ".mov", ".avi", ".webm", ".flv"},
    "audio": {".mp3", ".wav", ".ogg", ".flac", ".m4a", ".aac"},
    "texture": {".ktx", ".ktx2", ".pvr"},
}
EXCLUDED = {".git", ".godot", "__pycache__"}

def classify(path: Path) -> str:
    suffix = path.suffix.lower()
    for category, extensions in EXTENSIONS.items():
        if suffix in extensions:
            return category
    if path.parts[0] == "recursos":
        return "resource_other"
    if path.parts[0] in {"docs", "evidence", "PRESERVATION_SOURCE"}:
        return "documentation_or_evidence"
    if path.parts[0] in {"game", "tools", ".github"}:
        return "project_source"
    return "project_file"

def provenance(path: Path, category: str) -> str:
    if category in {"image", "video", "audio", "texture"}:
        return "UNVERIFIED_ASSET — add source URL, rights/status and SHA-256 review"
    if path.parts[0] == "recursos":
        return "RESOURCE_CATALOG — see recursos/README.md"
    return "PROJECT_FILE — provenance not applicable"

def main() -> None:
    rows = []
    for path in sorted(ROOT.rglob("*")):
        if not path.is_file() or path == OUTPUT or any(part in EXCLUDED for part in path.parts):
            continue
        rel = path.relative_to(ROOT).as_posix()
        category = classify(Path(rel))
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        mime = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
        rows.append((rel, category, path.suffix.lower(), mime, path.stat().st_size, digest, provenance(Path(rel), category)))
    with OUTPUT.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["path", "category", "extension", "mime_type", "size_bytes", "sha256", "provenance_status"])
        writer.writerows(rows)
    print(f"Indexed {len(rows)} files into {OUTPUT.name}")

if __name__ == "__main__":
    main()
