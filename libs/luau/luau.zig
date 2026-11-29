//! Minimal VM and source compiler ABI. Compile trusted source before loading.
pub const State = opaque {};
pub extern fn luaL_newstate() ?*State;
pub extern fn lua_close(state: *State) void;
pub extern fn luaL_sandbox(state: *State) void;
pub extern fn luaL_openlibs(state: *State) void;
pub extern fn luau_compile(source: [*]const u8, size: usize, options: ?*anyopaque, out_size: *usize) ?[*]u8;
pub extern fn luau_load(state: *State, chunk_name: [*:0]const u8, data: [*]const u8, size: usize, env: c_int) c_int;
pub extern "c" fn free(ptr: ?*anyopaque) void;
