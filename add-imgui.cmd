@echo off
setlocal
cd /d "%~dp0"
python tools\vendor_imgui.py || exit /b 1
zig build test || exit /b 1
zig build || exit /b 1
echo ImGui build and smoke tests passed.
