#!/bin/bash
set -euo pipefail

DATE=$(date +%Y%m%d_%H%M%S)
cd "$(dirname "$0")/.."
tar czf merged_export_$DATE.tar.gz backend frontend
echo "[Export] Project merged and exported: merged_export_$DATE.tar.gz"
