@echo off
setlocal
cd /d "%~dp0"
if not exist "libs\zmath\upstream\src\root.zig" (
    echo ERROR: Extract these files into the zdepends repository root.
    exit /b 1
)
findstr /L /C:"libs/zmath/upstream/src/root.zig" build.zig >nul || exit /b 1
echo Verified zmath root.zig entry point.
zig build %*
exit /b %ERRORLEVEL%
