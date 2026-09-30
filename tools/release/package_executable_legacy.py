"""Retired executable-grafting entry point; implementation is preserved in Git.

It omitted src/, bundled caches and patched an unrelated PE stub. Keep this
fail-closed pointer for old references; supported releases use Godot's exporter.
"""
import sys


def main() -> int:
    print("RETIRED: use tools/release/build_release.ps1 with the verified Godot 4.7.1 executable. "
          "The former grafting implementation is preserved in Git history.", file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
