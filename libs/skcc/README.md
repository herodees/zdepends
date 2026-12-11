# SKCC host shader compiler

Experimental alternative to sokol-shdc, upstream: https://github.com/floooh/skcc.

This wrapper compiles the upstream unity translation unit with Zig's C compiler.
It is opt-in and does not change Sokol or the existing shdc integration.
The upstream sources are included, pinned to `47ad7287cc2d1c95277c4b0d80add3e141332348`.

From the zdepends root, with Zig installed:

```sh
zig build -Dwith_skcc=true skcc
zig build -Dwith_skcc=true skcc-test
```

The supplied source archive records its commit in the ZIP comment;
that revision is locked in versions.json and upstream's LICENSE is preserved.
Commit the populated upstream directory and updated manifest. Later clean
checkouts with the recorded SHA can restore the same source using
`python tools/vendor_skcc.py`. The script handles read-only Git pack files
on Windows. Normal builds
never run Git or Python. The smoke test compiles GLSL to Zig with HLSL5 and
GLSL410 source output; it does not exercise D3D11 bytecode or rendering.
The Zig wrapper has not been compiled in the preparation environment.
