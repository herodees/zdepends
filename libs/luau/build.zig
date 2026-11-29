const std = @import("std");

pub fn create(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    const module = b.addModule("luau", .{
        .root_source_file = b.path("libs/luau/luau.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .link_libcpp = true,
    });
    module.addIncludePath(b.path("libs/luau/upstream/Common/include"));
    module.addIncludePath(b.path("libs/luau/upstream/Ast/include"));
    module.addIncludePath(b.path("libs/luau/upstream/Compiler/include"));
    module.addIncludePath(b.path("libs/luau/upstream/VM/include"));
    module.addCSourceFiles(.{
        .files = &@import("sources.zig").files,
        .flags = &.{"-std=c++17"},
    });
    module.addCMacro("LUA_API", "extern \"C\"");
    module.addCMacro("LUACODE_API", "extern \"C\"");
    return module;
}
