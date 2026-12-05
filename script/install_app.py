#!/usr/bin/env python3
"""Install a verified local Bael build and retain the two newest version backups."""
from pathlib import Path
import hashlib
import json
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import uuid

ROOT = Path(__file__).resolve().parents[1]
BACKUPS = ROOT / 'Respaldos'
IDENTIFIER = 'cl.sebastian.Bael'


def verify(app):
    subprocess.run(['/usr/bin/codesign', '--verify', '--deep', '--strict', str(app)], check=True)
    info = plistlib.loads((app / 'Contents/Info.plist').read_bytes())
    if info.get('CFBundleIdentifier') != IDENTIFIER:
        raise RuntimeError('El bundle no corresponde a Bael.')
    if not re.fullmatch(r'\d+\.\d+\.\d+', info.get('CFBundleShortVersionString', '')):
        raise RuntimeError('La versión de Bael no es válida.')
    return info


def running():
    return subprocess.run(['/usr/bin/pgrep', '-x', 'Bael'], stdout=subprocess.DEVNULL).returncode == 0


def backup(app, info):
    BACKUPS.mkdir(exist_ok=True)
    version = info['CFBundleShortVersionString']
    target = BACKUPS / f'Bael-{version}.zip'
    # Store a canonical Bael.app root even when installation uses a hidden staging name.
    with tempfile.TemporaryDirectory(prefix='bael-backup-') as temp:
        archive = Path(temp) / target.name
        canonical = Path(temp) / 'Bael.app'
        subprocess.run(['/usr/bin/ditto', '--norsrc', '--noextattr', str(app), str(canonical)], check=True)
        verify(canonical)
        subprocess.run(['/usr/bin/ditto', '--norsrc', '--noextattr', '-c', '-k', '--keepParent', str(canonical), str(archive)], check=True)
        staged = BACKUPS / ('.' + uuid.uuid4().hex + '.zip')
        try:
            shutil.copyfile(archive, staged)
            staged.replace(target)
        finally:
            staged.unlink(missing_ok=True)
    digest = hashlib.sha256(target.read_bytes()).hexdigest()
    target.with_suffix('.zip.sha256').write_text(f'{digest}  {target.name}\n')


def prune_backups():
    candidates = []
    for path in BACKUPS.glob('Bael-*.zip'):
        match = re.fullmatch(r'Bael-(\d+)\.(\d+)\.(\d+)\.zip', path.name)
        if match:
            candidates.append((tuple(map(int, match.groups())), path))
    for _, path in sorted(candidates, reverse=True)[2:]:
        path.unlink()
        path.with_suffix('.zip.sha256').unlink(missing_ok=True)


def install(source, destination):
    source = source.resolve(strict=True)
    if destination.name != 'Bael.app' or destination.is_symlink():
        raise RuntimeError('El destino debe ser un bundle Bael.app directo.')
    info = verify(source)
    if running():
        raise RuntimeError('Cierra Bael antes de instalar. El paquete ya está preparado.')
    destination.parent.mkdir(parents=True, exist_ok=True)
    stage = destination.parent / ('.Bael-install-' + uuid.uuid4().hex + '.app')
    previous = destination.parent / ('.Bael-previous-' + uuid.uuid4().hex + '.app')
    installed = False
    try:
        subprocess.run(['/usr/bin/ditto', '--norsrc', '--noextattr', str(source), str(stage)], check=True)
        verify(stage)
        if running():
            raise RuntimeError('Bael se abrió durante la instalación; no se reemplazó.')
        if destination.exists():
            old_info = verify(destination)
            backup(destination, old_info)
        backup(stage, info)
        if destination.exists():
            destination.rename(previous)
        stage.rename(destination)
        installed = True
        verify(destination)
    except BaseException:
        if installed:
            shutil.rmtree(destination)
        if previous.exists():
            previous.rename(destination)
        raise
    finally:
        if stage.exists():
            shutil.rmtree(stage)
    if previous.exists():
        shutil.rmtree(previous)
    prune_backups()
    print(json.dumps({'installed': str(destination), 'version': info['CFBundleShortVersionString'], 'build': info['CFBundleVersion'], 'backups': sorted(p.name for p in BACKUPS.glob('Bael-*.zip'))}, ensure_ascii=False))


if __name__ == '__main__':
    if len(sys.argv) != 3:
        raise SystemExit('Uso: python3 script/install_app.py origen/Bael.app /Applications/Bael.app')
    install(Path(sys.argv[1]), Path(sys.argv[2]).absolute())
