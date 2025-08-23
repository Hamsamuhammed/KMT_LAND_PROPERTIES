#!/usr/bin/env bash
set -euo pipefail

PROJECT="$HOME/Aqario"
BACKUP="$HOME/Aqario_backups"

echo ">> Enter: $PROJECT"
cd "$PROJECT"

echo ">> Disable husky / hooks (if any)"
rm -rf .husky .git/hooks 2>/dev/null || true

echo ">> Move heavy/old dirs out of repo (to $BACKUP)"
mkdir -p "$BACKUP"
for d in _archive frontend frontend_backup KMT_LAND_PROPERTIES Kmt-land-properties my-turborepo property-platform Kmtland_env; do
  [ -e "$d" ] && mv "$d" "$BACKUP"/ 2>/dev/null || true
done

echo ">> Remove nested .git (if any)"
find . -type d -name ".git" -not -path "./.git" -exec rm -rf {} + 2>/dev/null || true

echo ">> Fresh git init"
rm -rf .git
git init
git config user.name "Hamsamuhammed"
git config user.email "you@example.com"
git branch -M main

echo ">> Ensure minimal tree exists"
mkdir -p services/api services/web scripts app
[ -f README.md ] || echo "# Aqario" > README.md

echo ">> Write .gitignore"
cat > .gitignore <<EOF
# archived/old big dirs
_archive/
frontend/
frontend_backup/
KMT_LAND_PROPERTIES/
Kmt-land-properties/
my-turborepo/
property-platform/
Kmtland_env/

# env & logs & runtime
.env
.env.*
*.env
logs/
*.log
npm-debug.log*

# node / python caches
node_modules/
.next/
__pycache__/
*.pyc
dist/
build/

# editor
.vscode/
.DS_Store
EOF

echo ">> Add & commit"
git add -A
git commit -m "chore: fresh clean init for Aqario" || true

echo ">> Done. Now set remote and push (SSH recommended):"
echo "   git remote remove origin 2>/dev/null || true"
echo "   git remote add origin git@github.com:Hamsamuhammed/Aqario.git"
echo "   git push -u origin main"
