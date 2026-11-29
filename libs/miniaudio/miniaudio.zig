pub const Engine = opaque {};
pub extern fn zd_audio_create() ?*Engine;
pub extern fn zd_audio_destroy(engine: *Engine) void;
pub extern fn zd_audio_play(engine: *Engine, path: [*:0]const u8) c_int;
pub extern fn zd_audio_version() c_int;
