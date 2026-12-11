#!/usr/bin/env python3
"""One-time SKCC vendoring. Never invoked by the Zig build."""
import argparse
import json
import os
import re
import shutil
import stat
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "versions.json"
DEST = ROOT / "libs" / "skcc" / "upstream"
REQUIRED = ("LICENSE", "src/skcc.h", "src/app/main.c", "src/app/unity.h")


def git(*args, cwd=None):
    return subprocess.check_output(["git", *args], cwd=cwd, text=True).strip()


def remove_readonly(func, path, exc_info):
    """Retry removal of read-only Git pack files on Windows."""
    if not isinstance(exc_info[1], PermissionError):
        raise exc_info[1]
    os.chmod(path, stat.S_IREAD | stat.S_IWRITE)
    func(path)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--commit", help="Full upstream commit SHA for the initial checkout")
    args = parser.parse_args()
    versions = json.loads(MANIFEST.read_text(encoding="utf-8"))
    entry = versions["skcc"]
    locked = entry.get("commit")
    revision = args.commit or locked
    if revision and not re.fullmatch(r"[0-9a-f]{40}", revision):
        parser.error("Expected a full lowercase 40-character commit SHA")
    if locked and args.commit and locked != args.commit:
        parser.error("SKCC is already locked; review an explicit revision update separately")
    if DEST.exists():
        if locked and all((DEST / name).is_file() for name in REQUIRED):
            print(f"SKCC already populated (manifest lock: {locked}); existing files unchanged")
            return
        parser.error(f"{DEST} already exists without a complete locked checkout; inspect it first")

    with tempfile.TemporaryDirectory(prefix="skcc-vendor-", dir=DEST.parent) as temp:
        checkout = Path(temp) / "checkout"
        git("init", "--quiet", str(checkout))
        git("remote", "add", "origin", entry["repository"], cwd=checkout)
        git("fetch", "--depth=1", "origin", revision or entry["bootstrap_ref"], cwd=checkout)
        git("checkout", "--quiet", "--detach", "FETCH_HEAD", cwd=checkout)
        resolved = git("rev-parse", "HEAD", cwd=checkout)
        if revision and resolved != revision:
            raise RuntimeError(f"Expected {revision}, got {resolved}")
        missing = [name for name in REQUIRED if not (checkout / name).is_file()]
        if missing:
            raise RuntimeError("Unexpected upstream layout: " + ", ".join(missing))
        if (checkout / ".gitmodules").exists():
            raise RuntimeError("Unexpected Git submodules; review upstream before vendoring")
        shutil.rmtree(checkout / ".git", onerror=remove_readonly)
        entry["commit"] = resolved
        entry.pop("bootstrap_ref", None)
        updated = Path(temp) / "versions.json"
        updated.write_text(json.dumps(versions, indent=2) + "\n", encoding="utf-8")
        checkout.rename(DEST)
        try:
            updated.replace(MANIFEST)
        except OSError:
            DEST.rename(checkout)
            raise
    print(f"Vendored SKCC at {resolved}")


if __name__ == "__main__":
    main()
