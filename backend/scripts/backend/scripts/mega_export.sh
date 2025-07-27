#!/usr/bin/env bash
FINAL_PKG="KMT_LAND_PROPERTIES_FINAL"
DATE=$(date +"%Y%m%d-%H%M%S")
ZIP_NAME="backup-$DATE.zip"
rm -rf ~/$FINAL_PKG
mkdir ~/$FINAL_PKG
for dir in backend frontend scripts uploads logs; do
  [ -d "$dir" ] && cp -r "$dir" ~/$FINAL_PKG/
done
for f in .env README.md CHANGELOG.txt run.sh; do
  [ -f "$f" ] && cp "$f" ~/$FINAL_PKG/
done
if [ -d "backend/venv" ]; then
  source backend/venv/bin/activate
  pip freeze > ~/$FINAL_PKG/requirements.txt
  deactivate
elif [ -d "venv" ]; then
  source venv/bin/activate
  pip freeze > ~/$FINAL_PKG/requirements.txt
  deactivate
fi
cd ~/$FINAL_PKG
zip -r "$ZIP_NAME" .
echo "[OK] Mega export as $ZIP_NAME with requirements!"
