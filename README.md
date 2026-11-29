# zdepends

**Bootstrap repository, not a populated or build-tested release.**

A curated desktop game SDK for Zig 0.17.1. Windows and Linux are the intended targets. Each library has its own build entry and thin ABI module. Sokol uses its vendored upstream build with a local shader-tool dependency; zmath is imported directly. No changes to the upstream C/C++ source are intended. The initial ABI surfaces are deliberately small, not full bindings.

## Maintainer setup (one time)

Source retrieval was unavailable when this archive was prepared. On a networked machine with Git and Python 3, run `python tools/vendor.py` from this directory. It checks out the candidate revisions, removes nested Git metadata, redirects Sokol's shader dependency, generates a Luau source list and records full commits in `versions.json`. zmath HEAD is resolved on the first run and locked thereafter. Review all source licenses, source selections and the Sokol manifest before committing. The script is untested against live upstream repositories; it fails rather than silently ignoring a changed shader manifest. Some upstream optional dependencies (e.g. Emscripten) may still have remote entries; desktop builds are the intended scope. Do not publish until CI passes.

```
python tools/vendor.py
zig build test
```

Commit the populated `libs/*/upstream` directories, generated Luau source list and versions.json. They are deliberately not gitignored. No Python, Git checkout, or vendor script runs during normal Zig builds. Linux still needs native system graphics/audio development libraries. The shader compiler is a vendored host binary from sokol-tools-bin, not a runtime dependency. Engine shader build helper integration still needs verification.

## Engine integration (after populated repository passes CI)

Add zdepends as a local path dependency or fetch a tested release once when creating the engine manifest. Consumers should only need `zig build` afterward.

```zig
const deps = b.dependency("zdepends", .{ .target = target, .optimize = optimize });
root.addImport("sokol", deps.module("sokol"));
root.addImport("stb", deps.module("stb"));
root.addImport("miniaudio", deps.module("miniaudio"));
root.addImport("luau", deps.module("luau"));
```

Other proposed modules: lz4, fastnoise, enet, zmath. zvfs stays separate. CI is configured but has not run. The Zig package fingerprint, source selection, platform linker flags and ABI declarations need compiler validation. Do not treat this repository as a verified SDK until that is done.

## Maintenance

Original upstream licenses must accompany all vendored files. Do not add build outputs, nested .git folders, or downloaded caches. Keep wrapper changes separate from upstream code and document patches. Update locked revisions only in a reviewed commit. Luau sandboxing and execution limits are engine responsibilities; the smoke test only compiles and loads a trusted script.
