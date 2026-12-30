#!/usr/bin/env python3
"""Run mecha's command line on the current directory. Called by build.py, not by hand.

mecha prints its closing message through prompt_toolkit. On Windows prompt_toolkit
insists on a real console and raises NoConsoleScreenBufferError when stdout is a pipe,
which it always is here because build.py captures the output. The crash lands in the
captured log, build.py sees the word "error" in it and reports a failure that is not
real. Forcing plain-text output avoids the crash and changes nothing that mecha checks.
"""
import sys

try:
    import prompt_toolkit.output.defaults as _defaults
    import prompt_toolkit.shortcuts.utils as _utils
    from prompt_toolkit.output.plain_text import PlainTextOutput

    def _plain_output(stdout=None, always_prefer_tty=False):
        return PlainTextOutput(stdout or sys.stdout)

    _defaults.create_output = _plain_output
    _utils.create_output = _plain_output
except ImportError:  # prompt_toolkit absent or restructured: let mecha speak for itself
    pass

from mecha.cli import main

sys.argv = ["mecha", "."]
main()
