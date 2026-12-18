"""Fourward autonomous-development supervisor launcher.

Use the wrapper:  tools\fourward_autonomy\fourward.cmd <command>   (see README.md / PREFLIGHT.md)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # run with -I: no implicit script-dir import path

from fwa.cli import main  # noqa: E402

if __name__ == "__main__":
    sys.exit(main())
