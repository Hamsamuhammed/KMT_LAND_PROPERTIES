#!/usr/bin/env bash
set -euo pipefail
cd "$HOME/KMT_LAND_PROPERTIES/backups"
LAST=$(ls -1t backup_*.tar.gz | head -1)
rclone copy "\$LAST" mydrive:"KMT Land Properties/backups"
