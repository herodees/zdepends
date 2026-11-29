pub extern fn LZ4_versionNumber() c_int;
pub extern fn LZ4_compressBound(input_size: c_int) c_int;
pub extern fn LZ4_compress_default(src: [*]const u8, dst: [*]u8, src_size: c_int, dst_capacity: c_int) c_int;
pub extern fn LZ4_decompress_safe(src: [*]const u8, dst: [*]u8, compressed_size: c_int, dst_capacity: c_int) c_int;
