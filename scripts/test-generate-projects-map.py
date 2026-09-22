#!/usr/bin/env python3
"""Behavior test for generate-projects-map.py: finished projects in ~/Projects/Archive.

Builds the inventory against a temporary Projects folder (no real files are read or
written) and checks that the Archive folder is not listed as a project while every
archived project still appears on the Archived line.
"""
import importlib.util
import sys
import tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "generate_projects_map", Path(__file__).with_name("generate-projects-map.py"))
gpm = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gpm)

checks = []
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    (root / "alpha").mkdir()
    (root / "alpha" / "README.md").write_text("# Alpha\n\n- **Status:** Live\n")
    (root / "Archive" / "old-thing").mkdir(parents=True)
    (root / "Archive" / ".hidden").mkdir()
    gpm.PROJECTS = root
    out = gpm.build_inventory()
    checks = [
        ("active project listed", "**alpha**" in out),
        ("Archive folder not listed as a project", "**Archive**" not in out),
        ("archived project on the Archived line", "**Archived**" in out and "old-thing" in out),
        ("hidden folders skipped", ".hidden" not in out),
        ("project count excludes the archive", "**1 projects.**" in out),
    ]
    gpm.PROJECTS = root / "alpha"  # a Projects folder with no Archive at all
    out2 = gpm.build_inventory()
    checks.append(("no Archived line without an Archive folder", "**Archived**" not in out2))

failed = [name for name, ok in checks if not ok]
for name in failed:
    print(f"FAIL: {name}")
print(f"test-generate-projects-map: {len(checks) - len(failed)}/{len(checks)} passed")
sys.exit(1 if failed else 0)
