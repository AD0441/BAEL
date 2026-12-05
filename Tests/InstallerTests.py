"""macOS integration checks for rollback and version retention using disposable signed bundles."""
from pathlib import Path
import contextlib
import hashlib
import importlib.util
import io
import plistlib
import shutil
import subprocess
import tempfile
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('installer', ROOT / 'script/install_app.py')
installer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(installer)


class InstallerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='bael-install-tests-')
        self.root = Path(self.temp.name)
        self.backups = installer.BACKUPS
        self.running = installer.running
        self.verify = installer.verify
        installer.BACKUPS = self.root / 'Backups'
        installer.running = lambda: False
        self.destination = self.root / 'Applications/Bael.app'
        self.destination.parent.mkdir()

    def tearDown(self):
        installer.BACKUPS, installer.running, installer.verify = self.backups, self.running, self.verify
        self.temp.cleanup()

    def fixture(self, version):
        app = self.root / version / 'Bael.app'
        executable = app / 'Contents/MacOS/Bael'
        executable.parent.mkdir(parents=True)
        shutil.copyfile('/usr/bin/true', executable)
        executable.chmod(0o755)
        (app / 'Contents/Info.plist').write_bytes(plistlib.dumps({
            'CFBundleIdentifier': installer.IDENTIFIER, 'CFBundleExecutable': 'Bael',
            'CFBundlePackageType': 'APPL', 'CFBundleShortVersionString': version,
            'CFBundleVersion': '1'}))
        subprocess.run(['/usr/bin/codesign', '--force', '--sign', '-', str(app)], check=True, capture_output=True)
        return app

    def install(self, source):
        with contextlib.redirect_stdout(io.StringIO()):
            installer.install(source, self.destination)

    def test_failed_replacement_restores_previous_bundle(self):
        old, new = self.fixture('0.1.0'), self.fixture('0.2.0')
        self.install(old)
        def fail_final_verification(app):
            if app == self.destination:
                info = self.verify(app)
                if info['CFBundleShortVersionString'] == '0.2.0':
                    raise RuntimeError('Injected post-replacement failure')
                return info
            return self.verify(app)
        installer.verify = fail_final_verification
        with self.assertRaisesRegex(RuntimeError, 'Injected'):
            self.install(new)
        self.assertEqual(self.verify(self.destination)['CFBundleShortVersionString'], '0.1.0')
        self.assertFalse(list(self.destination.parent.glob('.Bael-*')))

    def test_three_installations_keep_two_canonical_verified_backups(self):
        for version in ['0.1.0', '0.2.0', '0.3.0']:
            self.install(self.fixture(version))
        self.assertEqual(sorted(p.name for p in installer.BACKUPS.glob('*.zip')), ['Bael-0.2.0.zip', 'Bael-0.3.0.zip'])
        for archive in installer.BACKUPS.glob('*.zip'):
            with zipfile.ZipFile(archive) as z:
                self.assertEqual({n.split('/')[0] for n in z.namelist()}, {'Bael.app'})
                info = plistlib.loads(z.read('Bael.app/Contents/Info.plist'))
                self.assertIn(info['CFBundleShortVersionString'], archive.name)
            self.assertTrue(archive.with_suffix('.zip.sha256').read_text().startswith(hashlib.sha256(archive.read_bytes()).hexdigest()))
        self.assertEqual(self.verify(self.destination)['CFBundleShortVersionString'], '0.3.0')

    def test_running_session_refuses_replacement(self):
        old, new = self.fixture('0.1.0'), self.fixture('0.2.0')
        self.install(old)
        installer.running = lambda: True
        with self.assertRaisesRegex(RuntimeError, 'Cierra Bael'):
            self.install(new)
        self.assertEqual(self.verify(self.destination)['CFBundleShortVersionString'], '0.1.0')


if __name__ == '__main__':
    unittest.main()
