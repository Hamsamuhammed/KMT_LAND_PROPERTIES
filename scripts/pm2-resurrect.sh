#!/usr/bin/env bash
set -e
pm2 resurrect || pm2 start ~/.pm2/dump.pm2 || true
pm2 status
