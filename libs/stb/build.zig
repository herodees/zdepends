const std = @import("std");

pub fn create(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    const module = b.addModule("stb", .{
        .root_source_file = b.path("libs/stb/stb.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    module.addIncludePath(b.path("libs/stb/upstream"));
    module.addCSourceFile(.{ .file = b.path("libs/stb/stb_impl.c"), .flags = &.{"-std=gnu11"} });
    return module;
}
