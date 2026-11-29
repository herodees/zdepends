const std = @import("std");

pub fn create(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    const module = b.addModule("lz4", .{
        .root_source_file = b.path("libs/lz4/lz4.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    module.addIncludePath(b.path("libs/lz4/upstream/lib"));
    module.addCSourceFile(.{ .file = b.path("libs/lz4/upstream/lib/lz4.c"), .flags = &.{"-std=gnu11"} });
    return module;
}
