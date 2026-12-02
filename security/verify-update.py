#!/usr/bin/env python3
"""Verify an Ed25519-signed manifest and a local image. Never installs anything."""
import argparse
import hashlib
import json
import pathlib
import re
import subprocess
import tempfile

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--manifest", required=True, type=pathlib.Path)
    p.add_argument("--signature", required=True, type=pathlib.Path)
    p.add_argument("--trusted-key", required=True, type=pathlib.Path)
    p.add_argument("--image", required=True, type=pathlib.Path)
    a = p.parse_args()
    with a.manifest.open("rb") as f:
        raw = f.read(65537)
    if len(raw) > 65536:
        raise ValueError("Manifest too large")
    with tempfile.TemporaryDirectory() as tmp:
        manifest = pathlib.Path(tmp) / "manifest.json"
        manifest.write_bytes(raw)
        subprocess.run(["openssl", "pkeyutl", "-verify", "-pubin", "-inkey",
                        str(a.trusted_key.resolve()), "-rawin", "-in", str(manifest),
                        "-sigfile", str(a.signature.resolve())], check=True)
    data = json.loads(raw)
    if data.get("schema") != 1 or data.get("product") != "clover-splash-obsidian" or data.get("architecture") != "x86_64":
        raise ValueError("Unsupported manifest")
    expected = data.get("sha256")
    size = data.get("size")
    if not isinstance(expected, str) or not re.fullmatch("[0-9a-f]{64}", expected):
        raise ValueError("Invalid SHA-256")
    if type(size) is not int or size <= 0:
        raise ValueError("Invalid image size")
    digest = hashlib.sha256()
    count = 0
    with a.image.open("rb") as f:
        while chunk := f.read(1024 * 1024):
            count += len(chunk)
            if count > size:
                raise ValueError("Image exceeds signed size")
            digest.update(chunk)
    if count != size or digest.hexdigest() != expected:
        raise ValueError("Image integrity check failed")
    print("Signature and image verified; no installation performed.")

if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, TypeError, subprocess.CalledProcessError) as e:
        raise SystemExit("Verification failed: " + str(e))
