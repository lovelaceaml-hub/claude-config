#!/usr/bin/env python3
"""Behavior test for render-cloud-policy.py.

Renders the real INSTRUCTIONS.md and a few synthetic sources (no files are
written) and checks the cloud copy is path-free, dash-free, versioned, and that
an unhandled Mac path in the source stops the render instead of leaking.
"""
import importlib.util
import sys
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "render_cloud_policy", Path(__file__).with_name("render-cloud-policy.py"))
rcp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rcp)

EM = chr(0x2014)
EN = chr(0x2013)
real = rcp.SOURCE.read_text(encoding="utf-8")
out = rcp.render(real)

checks = [
    ("no /Users/anthony", "/Users/anthony" not in out),
    ("no ~/.claude", "~/.claude" not in out),
    ("no em or en dash", EM not in out and EN not in out),
    ("no Mac-only skill reference", "anthony-mac-environment" not in out),
    ("version stamped", rcp.source_version(real) in out),
    ("cloud section present", "## Cloud sessions" in out),
    ("every kept section present", all("## " + name in out for name in rcp.KEEP_SECTIONS)),
    ("approval rule kept", "Always ask first" in out),
    ("PHI rule says never", "never go into a cloud session" in out),
    ("lint passes on the render", rcp.lint_text(out) == []),
    ("render is deterministic", rcp.render(real) == out),
]

# An unhandled Mac path in the source must stop the render.
leaky = real.replace("## Finishing\n", "## Finishing\n\nSee /Users/anthony/secret-notes.md.\n", 1)
try:
    rcp.render(leaky)
    checks.append(("unhandled Mac path stops the render", False))
except rcp.RenderError:
    checks.append(("unhandled Mac path stops the render", True))

# A missing section must stop the render.
try:
    rcp.render(real.replace("## Finishing", "## Done", 1))
    checks.append(("missing section stops the render", False))
except rcp.RenderError:
    checks.append(("missing section stops the render", True))

# The lint catches dashes and paths in any text.
bad = "a " + EM + " b\nsee ~/.claude/x\nand /Users/anthony/Projects\n"
checks.append(("lint finds three problems", len(rcp.lint_text(bad, "x")) == 3))

# A changed source changes the version.
checks.append(("version follows the source", rcp.source_version(real + " ") != rcp.source_version(real)))

failed = [name for name, ok in checks if not ok]
for name in failed:
    print(f"FAIL: {name}")
print(f"test-render-cloud-policy: {len(checks) - len(failed)}/{len(checks)} passed")
sys.exit(1 if failed else 0)
