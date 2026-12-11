#!/usr/bin/env python3
"""Maintainer only: populate committed source snapshots; never called by Zig."""
import json
import pathlib
import re
import shutil
import stat
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
SOURCES = {
    'stb': ('nothings/stb', 'a7d4c21'),
    'miniaudio': ('mackron/miniaudio', '0.11.26'),
    'luau': ('luau-lang/luau', '0.692'),
    'lz4': ('lz4/lz4', 'v1.10.0'),
    'fastnoise': ('Auburn/FastNoiseLite', 'v1.1.1'),
    'enet': ('lsalzman/enet', 'v1.3.18'),
    'sokol': ('floooh/sokol-zig', '3cfccad6ece1280ce46fe79de22e15bbbdb7211f'),
    'shdc': ('floooh/sokol-tools-bin', '6801e61ab7ea64dd9369ae9ff2f46d20c61fc655'),
    'zmath': ('zig-gamedev/zmath', 'HEAD'),
}

def git(*args, cwd=None):
    return subprocess.check_output(['git', *args], cwd=cwd, text=True).strip()

def remove_tree(path):
    """Remove a tree, including read-only Git pack files on Windows."""
    def retry_readonly(function, filename, exc_info):
        if not isinstance(exc_info[1], PermissionError):
            raise exc_info[1]
        pathlib.Path(filename).chmod(stat.S_IREAD | stat.S_IWRITE)
        function(filename)

    shutil.rmtree(path, onerror=retry_readonly)


def main():
    lock = ROOT / 'versions.json'
    existing = json.loads(lock.read_text()) if lock.exists() else {}
    # Preserve separately managed snapshots, including the local zig-ecs module.
    resolved = dict(existing)
    with tempfile.TemporaryDirectory() as tmp:
        stage = pathlib.Path(tmp)
        for name, (repo, ref) in SOURCES.items():
            ref = existing.get(name, {}).get('commit', ref)
            checkout = stage / name
            print(f'Fetching {name}: {ref}', flush=True)
            git('clone', '--quiet', '--no-checkout', 'https://github.com/' + repo + '.git', str(checkout))
            git('checkout', '--quiet', '--detach', ref, cwd=checkout)
            commit = git('rev-parse', 'HEAD', cwd=checkout)
            if (checkout / '.gitmodules').exists():
                git('submodule', 'update', '--init', '--recursive', cwd=checkout)
            for p in sorted(checkout.rglob('.git'), key=lambda p: len(p.parts), reverse=True):
                if p.is_dir():
                    remove_tree(p)
                else:
                    p.chmod(stat.S_IREAD | stat.S_IWRITE)
                    p.unlink()
            resolved[name] = {'repository': 'https://github.com/' + repo, 'commit': commit}
        # Keep Sokol's own platform setup but redirect its shader package to local sources.
        manifest = stage / 'sokol' / 'build.zig.zon'
        text = manifest.read_text()
        pattern = r'(\.\w+\s*=\s*)\.\{(?=[^{}]*sokol-tools-bin)[^{}]*\}'
        text, count = re.subn(pattern, r'\1.{ .path = "../../shdc/upstream", .lazy = true }', text)
        if count != 1:
            raise RuntimeError('Sokol shader dependency layout changed; inspect manifest before publishing.')
        manifest.write_text(text)
        # Generate explicit source list for the Luau interpreter and compiler only.
        luau = stage / 'luau'
        files = []
        for component in ('Common', 'Ast', 'Compiler', 'VM'):
            files.extend(sorted(p.relative_to(luau).as_posix() for p in (luau / component / 'src').glob('*.cpp')))
        if not files: raise RuntimeError('No Luau sources found')
        (ROOT / 'libs/luau/sources.zig').write_text('pub const files = [_][]const u8{\n' + ''.join(f'    "libs/luau/upstream/{f}",\n' for f in files) + '};\n')
        for name in SOURCES:
            dest = ROOT / 'libs' / name / 'upstream'
            dest.parent.mkdir(parents=True, exist_ok=True)
            if dest.exists():
                remove_tree(dest)
            shutil.copytree(stage / name, dest)
        lock.write_text(json.dumps(resolved, indent=2) + '\n')
    print('Snapshots populated. Review licenses and run zig build test before committing.')

if __name__ == '__main__':
    main()
