//! Minimal C ABI bindings for the vendored dcimgui revision.
//! Keep context ownership and all UI calls on the render thread.

pub const Context = opaque {};
pub const FontAtlas = opaque {};
pub const Vec2 = extern struct { x: f32, y: f32 };
pub const WindowFlags = c_int;

pub extern fn igCreateContext(shared_font_atlas: ?*FontAtlas) ?*Context;
pub extern fn igDestroyContext(context: ?*Context) void;
pub extern fn igGetVersion() ?[*:0]const u8;
pub extern fn igBegin(name: [*:0]const u8, open: ?*bool, flags: WindowFlags) bool;
pub extern fn igEnd() void;
pub extern fn igText(format: [*:0]const u8, ...) void;
pub extern fn igShowDemoWindow(open: ?*bool) void;

/// Text without treating the caller's string as a printf format.
pub fn text(value: [*:0]const u8) void {
    igText("%s", value);
}
