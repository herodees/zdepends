const std = @import("std");

// SKCC is a build-time tool: never use the game target here.
pub fn create(b: *std.Build) *std.Build.Step.Compile {
    const host = b.graph.host;
    const root = b.createModule(.{
        .target = host,
        .optimize = .ReleaseFast,
        .link_libc = true,
    });
    root.addIncludePath(b.path("libs/skcc/upstream/src"));
    root.addCSourceFile(.{
        .file = b.path("libs/skcc/upstream/src/app/main.c"),
        .flags = &.{"-std=c99"},
    });
    if (host.result.os.tag == .windows) {
        root.addCMacro("_CRT_SECURE_NO_WARNINGS", "1");
    } else {
        root.linkSystemLibrary("m", .{});
    }
    return b.addExecutable(.{ .name = "skcc", .root_module = root });
}

pub fn addSmokeTest(b: *std.Build, compiler: *std.Build.Step.Compile) *std.Build.Step {
    const run = b.addRunArtifact(compiler);
    run.addArg("--input");
    run.addFileArg(b.path("tests/skcc_smoke.glsl"));
    run.addArg("--output");
    _ = run.addOutputFileArg("skcc_smoke.glsl.zig");
    run.addArgs(&.{ "--slang", "hlsl5:glsl410", "--format", "sokol_zig" });
    return &run.step;
}
