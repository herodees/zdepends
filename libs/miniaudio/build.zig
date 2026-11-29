const std = @import("std");

pub fn create(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    const module = b.addModule("miniaudio", .{
        .root_source_file = b.path("libs/miniaudio/miniaudio.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    module.addIncludePath(b.path("libs/miniaudio/upstream"));
    module.addCSourceFile(.{ .file = b.path("libs/miniaudio/audio_impl.c"), .flags = &.{"-std=gnu11"} });
    if (target.result.os.tag == .linux) {
        module.linkSystemLibrary("pthread", .{});
        module.linkSystemLibrary("dl", .{});
        module.linkSystemLibrary("m", .{});
    }
    return module;
}
