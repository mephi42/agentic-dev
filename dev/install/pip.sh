#!/bin/sh
# Usage: pip.sh REQUIREMENTS
set -e -u -x
if [ -s "$1" ]; then
    # pip before --break-system-packages rejects the flag but skips the env var:
    # https://github.com/pypa/pip/blob/26.2.1/src/pip/_internal/cli/parser.py#L270-L274
    PIP_BREAK_SYSTEM_PACKAGES=1 python3 -m pip install --no-cache-dir -r "$1"
fi
