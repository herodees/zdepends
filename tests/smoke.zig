const std = @import("std");
const stb = @import("stb");
const audio = @import("miniaudio");
const lz4 = @import("lz4");
const noise = @import("fastnoise");
const enet = @import("enet");
const luau = @import("luau");
const sokol = @import("sokol");
const zmath = @import("zmath");
const entt = @import("entt");

test "stb rejects invalid image" {
    var x: c_int = 0;
    var y: c_int = 0;
    var channels: c_int = 0;
    try std.testing.expect(stb.stbi_load_from_memory("bad", 3, &x, &y, &channels, 4) == null);
}

test "audio links without opening a device" {
    try std.testing.expect(audio.zd_audio_version() > 0);
}

test "lz4 round trip" {
    const input = "chunk chunk chunk chunk";
    var compressed: [128]u8 = undefined;
    var output: [input.len]u8 = undefined;
    const size = lz4.LZ4_compress_default(input, &compressed, input.len, compressed.len);
    try std.testing.expect(size > 0);
    const decoded = lz4.LZ4_decompress_safe(&compressed, &output, size, output.len);
    try std.testing.expectEqual(@as(c_int, input.len), decoded);
    try std.testing.expectEqualSlices(u8, input, &output);
}

test "noise is deterministic" {
    const a = noise.zd_noise2(123, 0.02, 10, 20);
    try std.testing.expectEqual(a, noise.zd_noise2(123, 0.02, 10, 20));
    try std.testing.expect(a >= -1 and a <= 1);
}

test "enet initializes" {
    try std.testing.expectEqual(@as(c_int, 0), enet.enet_initialize());
    defer enet.enet_deinitialize();
    try std.testing.expect(enet.enet_linked_version() != 0);
}

test "luau compiles and loads" {
    const state = luau.luaL_newstate() orelse return error.OutOfMemory;
    defer luau.lua_close(state);
    const source = "return 42";
    var len: usize = 0;
    const bytecode = luau.luau_compile(source, source.len, null, &len) orelse return error.OutOfMemory;
    defer luau.free(bytecode);
    try std.testing.expectEqual(@as(c_int, 0), luau.luau_load(state, "smoke", bytecode, len, 0));
}

test "graphics and math modules import" {
    _ = sokol.gfx;
    _ = zmath;
}


test "Dear ImGui creates and destroys a context" {
    const imgui = @import("imgui");
    const context = imgui.igCreateContext(null) orelse return error.OutOfMemory;
    defer imgui.igDestroyContext(context);
    try std.testing.expect(imgui.igGetVersion() != null);
}

test "entt registry lifecycle" {
    const Position = struct {
        x: f32,
        y: f32,
    };

    var registry = entt.Registry.init(std.testing.allocator);
    defer registry.deinit();

    const entity = registry.create();
    try std.testing.expect(registry.valid(entity));

    registry.add(entity, Position{ .x = 10, .y = 20 });
    try std.testing.expect(registry.has(Position, entity));
    try std.testing.expectEqual(Position{ .x = 10, .y = 20 }, registry.getConst(Position, entity));

    registry.get(Position, entity).x = 30;
    try std.testing.expectEqual(@as(f32, 30), registry.getConst(Position, entity).x);

    registry.destroy(entity);
    try std.testing.expect(!registry.valid(entity));
}
