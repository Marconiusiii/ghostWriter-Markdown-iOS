#!/bin/bash
# Extract a bounded publication and open its first HTML content file.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec python3 "$script_dir/open-ebraille.py" "$@"
