#!/usr/bin/env python3
"""Populate only the Dear ImGui snapshot; never change existing dependencies."""
import json
from pathlib import Path
import subprocess
import tempfile
import shutil
import zipfile

ROOT = Path(__file__).resolve().parents[1]
REPO = "https://github.com/floooh/dcimgui.git"
COMMIT = "2c0e382fc10771bbd5dac15fc34f7fab84f87917"
DEST = ROOT / "libs/imgui/upstream"


def main():
    lock = ROOT / "versions.json"
    versions = json.loads(lock.read_text(encoding="utf-8"))
    if DEST.exists():
        if versions.get("imgui", {}).get("commit") == COMMIT and (DEST / "src/cimgui.h").is_file():
            print("Dear ImGui snapshot already populated.")
            return
        raise SystemExit("Existing ImGui directory will not be overwritten.")
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        work = Path(tmp)
        checkout = work / "checkout"
        subprocess.run(["git", "clone", "--quiet", "--no-checkout", REPO, str(checkout)], check=True)
        archive = work / "source.zip"
        subprocess.run(["git", "-C", str(checkout), "archive", "--format=zip", "-o", str(archive), COMMIT], check=True)
        stage = work / "source"
        with zipfile.ZipFile(archive) as source:
            source.extractall(stage)
        for name in ("cimgui.h", "cimgui.cpp", "cimgui_internal.cpp", "imgui.cpp", "imgui_draw.cpp", "imgui_tables.cpp", "imgui_widgets.cpp", "imgui_demo.cpp"):
            if not (stage / "src" / name).is_file():
                raise RuntimeError(f"Missing upstream file: {name}")
        if not (stage / "LICENSE").is_file():
            raise RuntimeError("Missing upstream license")
        shutil.copytree(stage, DEST)
    versions["imgui"] = {"repository": REPO, "commit": COMMIT}
    lock.write_text(json.dumps(versions, indent=2) + "\n", encoding="utf-8")
    print("Dear ImGui sources populated; existing dependencies untouched.")


if __name__ == "__main__":
    main()
