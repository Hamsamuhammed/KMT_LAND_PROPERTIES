# scripts/fix_only.sh
#!/usr/bin/env bash
set -Eeuo pipefail

PM="" ; DEEP=0 ; FIX_HUSKY=1
while [[ $# -gt 0 ]]; do
  case "$1" in
    --pm) PM="${2:?}"; shift 2;;
    --deep) DEEP=1; shift;;
    --no-husky) FIX_HUSKY=0; shift;;
    *) echo "ℹ️ تجاهل العلم: $1"; shift;;
  esac
done

# اختر مدير الحزم إن لم يُحدد
if [[ -z "$PM" ]]; then
  if command -v pnpm >/dev/null; then PM=pnpm
  elif command -v npm >/dev/null; then PM=npm
  else PM=yarn
  fi
fi

echo "🛠️ Fix-only | PM=$PM  DEEP=$DEEP  HUSKY=$FIX_HUSKY"
echo "────────────────────────────────────────"

# 1) إصلاح git index التالف (إن وجد)
if [[ -d .git ]]; then
  if ! git status >/dev/null 2>&1; then
    echo "🔧 إصلاح git index…"
    rm -f .git/index || true
    git reset >/dev/null 2>&1 || true
    echo "✅ git index تم إصلاحه."
  else
    echo "✅ git سليم."
  fi
fi

# 2) تنظيف سريع
echo "🧹 تنظيف node_modules والمخرجات المؤقتة…"
rm -rf **/node_modules **/.next **/dist **/build **/.turbo **/.cache 2>/dev/null || true
find . -type f -name "*.log" -delete 2>/dev/null || true

# تنظيف أعمق (اختياري)
if [[ $DEEP -eq 1 ]]; then
  echo "🧨 Deep clean: حذف lock files…"
  find . -maxdepth 3 -type f \( -name "package-lock.json" -o -name "pnpm-lock.yaml" -o -name "yarn.lock" \) -delete 2>/dev/null || true
fi

# 3) تثبيت Husky (لو مطلوب وفيه prepare)
if [[ $FIX_HUSKY -eq 1 && -f package.json && "$(grep -c '"prepare": *"husky install"' package.json || true)" -gt 0 ]]; then
  echo "🐶 تثبيت husky…"
  case "$PM" in
    npm)  npm  i -D husky || true;;
    pnpm) pnpm add -D husky || true;;
    yarn) yarn add -D husky || true;;
  esac
  npx husky install || true
else
  echo "ℹ️ تخطّي husky."
fi

# 4) تلميحات لبيئة UserLAnd/Termux (شبكات)
echo "🌐 نصيحة Next.js في البيئات المقيدة:"
echo "   استخدمي HOST=0.0.0.0 و PORT مخصص، مثل:"
echo "   HOST=0.0.0.0 PORT=3000 $PM run dev"
echo "   ولو API: PORT=4000 $PM run dev"

echo "✅ Fix-only انتهى. اعيدي التثبيت والتشغيل حسب مشروعك."
