#!/usr/bin/env python3
"""Focused checks for the shared instructions generator."""

from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("shared-policy.py")
POLICY = runpy.run_path(str(SCRIPT))
SOURCE = SCRIPT.parent.parent / "INSTRUCTIONS.md"


class SharedPolicyTests(unittest.TestCase):
    def setUp(self):
        self.block = POLICY["render"](SOURCE.read_text(encoding="utf-8"))

    def test_preserves_project_edits_on_insert_and_refresh(self):
        instructions = "# Project\n\nKeep this line.  \n\n\n"
        insert = POLICY["with_block"](instructions, self.block)
        self.assertTrue(insert.startswith(instructions))
        suffix = "\n## More project guidance\n"
        stale = insert.replace("## Shared operating rules", "## Stale") + suffix
        self.assertEqual(POLICY["with_block"](stale, self.block), insert + suffix)

    def test_rejects_work_only_source_and_malformed_boundaries(self):
        with self.assertRaisesRegex(ValueError, "work guidance"):
            POLICY["render"](SOURCE.read_text(encoding="utf-8") + "\nAdvanceClaim\n")
        with self.assertRaisesRegex(ValueError, "exactly one"):
            POLICY["with_block"]("# Project\n" + POLICY["START"], self.block)

    def test_separates_check_from_write(self):
        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory) / "AGENTS.md"
            target.write_text("# Project\n", encoding="utf-8")
            command = [sys.executable, str(SCRIPT), str(target)]
            stale = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(stale.returncode, 1)
            self.assertEqual(target.read_text(encoding="utf-8"), "# Project\n")
            updated = subprocess.run(command + ["--write"], capture_output=True, text=True)
            self.assertEqual(updated.returncode, 0, updated.stderr)
            current = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(current.returncode, 0, current.stderr)
            self.assertEqual(updated.stdout, current.stdout)


if __name__ == "__main__":
    unittest.main()
