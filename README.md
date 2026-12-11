# zdepends

**Bootstrap repository, not a populated or build-tested release.**

A curated desktop game SDK for Zig 0.17.1. Windows and Linux are the intended targets. Each library has its own build entry and thin ABI module. Sokol uses its vendored upstream build with a local shader-tool dependency; zmath and zig-ecs are imported directly. No changes to the upstream C/C++ source are intended. The initial ABI surfaces are deliberately small, not full bindings.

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
root.addImport("ecs", deps.module("zig-ecs"));
```

Other proposed modules: lz4, fastnoise, enet, zmath. zvfs stays separate. CI is configured but has not run. The Zig package fingerprint, source selection, platform linker flags and ABI declarations need compiler validation. Do not treat this repository as a verified SDK until that is done.

## zig-ecs (native Zig ECS)

The supplied `libs/zig-ecs` snapshot is a native Zig ECS, not the C++ EnTT
library. The public `zig-ecs` module points to `libs/zig-ecs/src/ecs.zig` and
uses the engine's target and optimization settings. It requires no C/C++
linking, additional manifest dependency, or vendor download.

```zig
const std = @import("std");
const ecs = @import("ecs");

const Position = struct { x: f32, y: f32 };

pub fn example(allocator: std.mem.Allocator) void {
    var registry = ecs.Registry.init(allocator);
    defer registry.deinit();

    const entity = registry.create();
    registry.add(entity, Position{ .x = 10, .y = 20 });
    registry.get(Position, entity).x += 1;
    registry.destroy(entity);
}
```

Run `zig build test` to exercise the registry lifecycle smoke test.
The local package declares version 1.0.0 and minimum Zig 0.17.0.
Compatibility with the root package's Zig 0.17.1 is not yet build-tested.
The supplied snapshot has no verified upstream URL, commit, or license file.
Restore and verify its original license and provenance before redistribution.
Keep the existing `libs/zig-ecs` directory committed; `tools/vendor.py` does not
fetch or replace this snapshot.

## Maintenance

Original upstream licenses must accompany all vendored files. Do not add build outputs, nested .git folders, or downloaded caches. Keep wrapper changes separate from upstream code and document patches. Update locked revisions only in a reviewed commit. Luau sandboxing and execution limits are engine responsibilities; the smoke test only compiles and loads a trusted script.

## Optional SKCC shader compiler

SKCC is an experimental source-built alternative to sokol-shdc. Existing
SHDC paths and default dependency builds are unchanged. This archive includes
its Zig wrapper and upstream sources from the supplied GitHub archive.

```sh
zig build -Dwith_skcc=true skcc
zig build -Dwith_skcc=true skcc-test
```

The install step writes `zig-out/bin/skcc` (or `skcc.exe` on Windows).
SKCC is already vendored and locked in `versions.json` at `47ad7287cc2d1c95277c4b0d80add3e141332348`.
If restoring a missing upstream directory, run `python tools/vendor_skcc.py`.
The script handles read-only Git pack files on Windows.
Commit `libs/skcc/upstream` and the updated manifest. The vendor script is
not part of normal builds. See `libs/skcc/README.md` for details.

Engine build integration is opt-in (not applied to ZEngine by this change):

```zig
const deps = b.dependency("zdepends", .{
    .target = target,
    .optimize = optimize,
    .with_skcc = true,
});
const shader_run = b.addRunArtifact(deps.artifact("skcc"));
// Add the existing shader input, include tracking, output and CLI flags.
```

The compiler targets the build host, even if the engine is cross-compiled.
Keep SHDC until SKCC output is validated against engine shader and GPU tests.
