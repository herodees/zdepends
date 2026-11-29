const std = @import("std");

pub fn create(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    const module = b.addModule("fastnoise", .{
        .root_source_file = b.path("libs/fastnoise/fastnoise.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    module.addIncludePath(b.path("libs/fastnoise/upstream/C"));
    // FastNoiseLite hashes rely on wrapping signed integer arithmetic.
    // Keep this flag local to the FastNoiseLite implementation.
    module.addCSourceFile(.{
        .file = b.path("libs/fastnoise/noise_impl.c"),
        .flags = &.{ "-std=gnu11", "-fwrapv" },
    });
    return module;
}
