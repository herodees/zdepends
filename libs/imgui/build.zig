const std = @import("std");

pub fn create(
    b: *std.Build,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) *std.Build.Module {
    const module = b.addModule("imgui", .{
        .root_source_file = b.path("libs/imgui/imgui.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .link_libcpp = true,
    });
    module.addIncludePath(b.path("libs/imgui/upstream/src"));
    module.addCSourceFiles(.{
        .root = b.path("libs/imgui/upstream/src"),
        .files = &.{
            "cimgui.cpp",
            "cimgui_internal.cpp",
            "imgui.cpp",
            "imgui_draw.cpp",
            "imgui_tables.cpp",
            "imgui_widgets.cpp",
            "imgui_demo.cpp",
        },
        .flags = &.{"-std=c++17"},
    });
    return module;
}
