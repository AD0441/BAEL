#!/usr/bin/env python3
"""Collect fresh synthetic Debug UI states; requires Screen Recording permission.

Build a signed Debug .app first and close Bael. This script never opens a real
vault, alters a bundle, authorizes Keychain access, or stops an existing app.
"""
from pathlib import Path
import argparse
import json
import hashlib
import plistlib
import shutil
import subprocess
import time

NAMES = (
    "treatment-es-light", "files-es-light", "data-es-light",
    "data-en-minimum-dark", "history-en-dark", "scope-es-minimum-dark",
    "context-review-es-light", "context-review-en-minimum-dark",
    "human-review-en-dark", "batch-human-review-es-minimum", "management-help-es",
    "legacy-key-guard-es-light", "history-warning-en-minimum-dark",
)


def collect(app: Path, target: Path) -> None:
    if not (app / "Contents/MacOS/Bael").is_file():
        raise RuntimeError("Provide a signed Bael Debug .app bundle.")
    info=plistlib.loads((app / "Contents/Info.plist").read_bytes())
    executable=(app / "Contents/MacOS/Bael").read_bytes()
    if info.get("CFBundleIdentifier") != "cl.sebastian.Bael" or b"--capture-closure" not in executable:
        raise RuntimeError("Synthetic capture requires the Bael Debug harness.")
    if subprocess.run(["/usr/bin/pgrep", "-x", "Bael"], capture_output=True).returncode == 0:
        raise RuntimeError("Close Bael before starting synthetic capture.")
    source = Path.home() / "Library/Containers/cl.sebastian.Bael/Data/Library/Application Support/Bael/Validation/closure-0.7-round3"
    source.mkdir(parents=True, exist_ok=True)
    # Only the explicit synthetic capture files owned by this developer check.
    for name in NAMES:
        for suffix in (".png", ".state.json", ".captured"):
            (source / (name + suffix)).unlink(missing_ok=True)
    (source / "capture-scope.txt").unlink(missing_ok=True)
    (source / "failure.txt").unlink(missing_ok=True)
    target.mkdir(parents=True, exist_ok=True)
    (target / "capture-run.json").write_text(json.dumps({"version":info.get("CFBundleShortVersionString"),"build":info.get("CFBundleVersion"),"binarySHA256":hashlib.sha256(executable).hexdigest(),"synthetic":True,"functionalAcceptance":False},sort_keys=True) + "\n")
    subprocess.run(["/usr/bin/open", "-n", str(app), "--args", "--capture-closure", "--capture-windowserver"], check=True)
    seen = set()
    deadline = time.monotonic() + 180
    while len(seen) < len(NAMES) and time.monotonic() < deadline:
        if (source / "failure.txt").exists():
            raise RuntimeError("The synthetic UI fixture failed; no acceptance.")
        for name in NAMES:
            state = source / (name + ".state.json")
            if name in seen or not state.exists():
                continue
            try:
                metadata = json.loads(state.read_text())
            except (OSError, json.JSONDecodeError):
                continue
            method = "windowServer"
            if name == "management-help-es":
                # WindowServer can capture the popover's opening scale animation.
                # Use the native content bitmap emitted by the same capture ID.
                until = time.monotonic() + 3
                while not (source / (name + ".png")).exists() and time.monotonic() < until:
                    time.sleep(0.05)
                shutil.copyfile(source / (name + ".png"), target / (name + ".png"))
                method = "appKitPopover"
            else:
                result = subprocess.run(["/usr/sbin/screencapture", "-x", "-o", "-l" + str(metadata["windowID"]), str(target / (name + ".png"))], capture_output=True)
                if result.returncode:
                    raise RuntimeError("WindowServer capture failed; check Screen Recording permission.")
            metadata["captureMethod"] = method
            (target / (name + ".state.json")).write_text(json.dumps(metadata, sort_keys=True) + "\n")
            # The app holds this exact state until this capture ID is acknowledged.
            if method == "windowServer":
                (source / (name + ".captured")).write_text(metadata["captureID"])
            seen.add(name)
            print(name, method, flush=True)
        time.sleep(0.05)
    if len(seen) != len(NAMES):
        raise RuntimeError("Incomplete native capture matrix; no acceptance.")
    while not (source / "capture-scope.txt").exists() and time.monotonic() < deadline:
        time.sleep(0.05)
    if not (source / "capture-scope.txt").exists():
        raise RuntimeError("Fixture cleanup was not confirmed.")
    shutil.copyfile(source / "capture-scope.txt", target / "capture-scope.txt")
    print("Collected all 13 synthetic states. Functional and accessibility acceptance are separate.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    try:
        collect(args.app.resolve(), args.output.resolve())
    except (OSError, RuntimeError, subprocess.SubprocessError) as error:
        parser.exit(1, str(error) + "\n")
