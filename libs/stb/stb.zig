//! Minimal raw image decoding interface. Free images with stbi_image_free.
pub extern fn stbi_load_from_memory(data: [*]const u8, len: c_int, x: *c_int, y: *c_int, channels: *c_int, desired_channels: c_int) ?[*]u8;
pub extern fn stbi_image_free(data: ?*anyopaque) void;
pub extern fn stbi_failure_reason() ?[*:0]const u8;
