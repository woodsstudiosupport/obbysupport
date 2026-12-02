# Clover Protect — update verification

Requires Python 3.8+ and OpenSSL 3. The verifier checks a detached Ed25519 signature over the exact manifest bytes and validates the local image's SHA-256 and byte count.

Manifest fields: schema (1), product (clover-splash-obsidian), architecture (x86_64), sha256 (lowercase hex), size (positive integer). No production signing key is included.

Run: python3 security/verify-update.py --manifest manifest.json --signature manifest.sig --trusted-key trusted.pem --image system.img

The trusted public key must come from an independently provisioned, protected trust store, never the update download. This development CLI accepts a caller-supplied key; it is not a privileged production updater. Before installation, enforce anti-rollback, signed version and channel metadata, key rotation, and immutable staging or verification of the exact bytes written. No disk writes are performed. Secure Boot, package installation and privileged service authorization remain pending.
