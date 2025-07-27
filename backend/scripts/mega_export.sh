#!/bin/bash
set -euo pipefail

DATE=$(date +%Y%m%d_%H%M%S)
cd "$(dirname "$0")/.."
tar czf mega_full_$DATE.tar.gz .
echo "[MegaExport] Full project exported: mega_full_$DATE.tar.gz"
