#!/usr/bin/env bash
set -euo pipefail
find "$HOME/KMT_LAND_PROPERTIES/logs" -type f -iname "*.log" -mtime +7 -delete
