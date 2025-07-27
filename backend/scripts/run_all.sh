#!/bin/bash
set -euo pipefail

bash "$(dirname "$0")/cleanup_project.sh"
bash "$(dirname "$0")/check_scripts.sh"
bash "$(dirname "$0")/auto_backup.sh"
bash "$(dirname "$0")/upload_backup.sh"
bash "$(dirname "$0")/update_images.sh"
echo "[All] Project ready! Start server as usual."
