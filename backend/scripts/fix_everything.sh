#!/bin/bash
set -euo pipefail

bash "$(dirname "$0")/cleanup_project.sh"
bash "$(dirname "$0")/fix_project.sh"
bash "$(dirname "$0")/healthcheck.sh"
echo "[FixAll] Everything checked & fixed!"
