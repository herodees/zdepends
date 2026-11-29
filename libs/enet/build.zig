const std = @import("std");

pub fn create(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    const module = b.addModule("enet", .{
        .root_source_file = b.path("libs/enet/enet.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    module.addIncludePath(b.path("libs/enet/upstream/include"));
    const platform = if (target.result.os.tag == .windows) "win32.c" else "unix.c";
    module.addCSourceFiles(.{
        .root = b.path("libs/enet/upstream"),
        .files = &.{ "callbacks.c", "compress.c", "host.c", "list.c", "packet.c", "peer.c", "protocol.c", platform },
        .flags = &.{"-std=gnu11"},
    });
    if (target.result.os.tag == .windows) {
        module.linkSystemLibrary("ws2_32", .{});
        module.linkSystemLibrary("winmm", .{});
    } else {
        module.addCMacro("HAS_SOCKLEN_T", "1");
        module.addCMacro("HAS_FCNTL", "1");
        module.addCMacro("HAS_POLL", "1");
        module.addCMacro("HAS_GETADDRINFO", "1");
        module.addCMacro("HAS_GETNAMEINFO", "1");
        module.addCMacro("HAS_INET_PTON", "1");
        module.addCMacro("HAS_INET_NTOP", "1");
    }
    return module;
}
