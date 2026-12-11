const std = @import("std");
const stb = @import("libs/stb/build.zig");
const audio = @import("libs/miniaudio/build.zig");
const lz4 = @import("libs/lz4/build.zig");
const noise = @import("libs/fastnoise/build.zig");
const luau = @import("libs/luau/build.zig");
const imgui = @import("libs/imgui/build.zig");
const enet = @import("libs/enet/build.zig");
const skcc = @import("libs/skcc/build.zig");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const with_skcc = b.option(bool, "with_skcc", "Build the experimental SKCC host compiler") orelse false;
    if (with_skcc) {
        const compiler = skcc.create(b);
        const install = b.addInstallArtifact(compiler, .{});
        b.getInstallStep().dependOn(&install.step);
        b.step("skcc", "Install the SKCC host compiler").dependOn(&install.step);
        b.step("skcc-test", "Compile a shader to Zig with SKCC").dependOn(skcc.addSmokeTest(b, compiler));
    }

    const ui = imgui.create(b, target, optimize);
    const graphics = b.dependency("sokol", .{
        .target = target,
        .optimize = optimize,
        .with_sokol_imgui = true,
    });
    graphics.artifact("sokol_clib").root_module.addIncludePath(
        b.path("libs/imgui/upstream/src"),
    );
    const graphics_module = b.addModule("sokol", .{
        .root_source_file = b.path("libs/sokol/sokol.zig"),
        .target = target,
        .optimize = optimize,
    });
    graphics_module.addImport("upstream", graphics.module("sokol"));
    graphics_module.addImport("imgui_dependency", ui);
    const modules = .{
        .stb = stb.create(b, target, optimize),
        .miniaudio = audio.create(b, target, optimize),
        .lz4 = lz4.create(b, target, optimize),
        .fastnoise = noise.create(b, target, optimize),
        .luau = luau.create(b, target, optimize),
        .enet = enet.create(b, target, optimize),
        .sokol = graphics_module,
        .ecs = b.addModule("zig-ecs", .{
            .root_source_file = b.path("libs/zig-ecs/src/ecs.zig"),
            .target = target,
            .optimize = optimize,
        }),
        .zmath = b.addModule("zmath", .{
            .root_source_file = b.path("libs/zmath/upstream/src/root.zig"),
            .target = target,
            .optimize = optimize,
        }),
    };
    const root = b.createModule(.{
        .root_source_file = b.path("tests/smoke.zig"),
        .target = target,
        .optimize = optimize,
    });
    root.addImport("stb", modules.stb);
    root.addImport("miniaudio", modules.miniaudio);
    root.addImport("lz4", modules.lz4);
    root.addImport("fastnoise", modules.fastnoise);
    root.addImport("luau", modules.luau);
    root.addImport("enet", modules.enet);
    root.addImport("sokol", modules.sokol);
    root.addImport("zmath", modules.zmath);
    root.addImport("ecs", modules.ecs);
    root.addImport("imgui", ui);
    const tests = b.addTest(.{ .root_module = root });
    const run = b.addRunArtifact(tests);
    b.step("test", "Run dependency smoke tests").dependOn(&run.step);
    b.default_step.dependOn(&tests.step);

    const demo_root = b.createModule(.{
        .root_source_file = b.path("tests/imgui_demo.zig"),
        .target = target,
        .optimize = optimize,
    });
    demo_root.addImport("sokol", graphics_module);
    demo_root.addImport("imgui", ui);
    const demo = b.addExecutable(.{ .name = "imgui-demo", .root_module = demo_root });
    const run_demo = b.addRunArtifact(demo);
    b.step("imgui-demo", "Run the interactive ImGui demo").dependOn(&run_demo.step);
}
