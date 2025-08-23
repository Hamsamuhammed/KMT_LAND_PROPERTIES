#!/usr/bin/env bash
set -euo pipefail

# 0) نسخة احتياطية سريعة
mkdir -p _archive
for x in Aqario kmtland_env aqario frontend_backup frontend backend devops data database docs node_modules .turbo venv ; do
  [ -e "$x" ] && mv "$x" "_archive/$x.$(date +%F-%H%M%S)" || true
done

# 1) نحافظ على المجلدات الأساسية
mkdir -p apps/web/src/{pages,components,lib} apps/web/public/images
mkdir -p services/api/src
mkdir -p infrastructure/docker/nginx/conf.d
mkdir -p scripts

# 2) امسحي أي lock/node_modules قديمة تمنع التوافق
rm -rf node_modules package-lock.json yarn.lock pnpm-lock.yaml 2>/dev/null || true
rm -rf apps/web/node_modules apps/web/{package-lock.json,yarn.lock,pnpm-lock.yaml} || true
rm -rf services/api/node_modules services/api/{package-lock.json,yarn.lock,pnpm-lock.yaml} || true

# 3) ملفات package.json مضمونة
cat > apps/web/package.json <<'JSON'
{
  "name": "aqario-web",
  "private": true,
  "version": "1.0.0",
  "scripts": {
    "dev": "next dev -p 3000",
    "build": "next build",
    "start": "next start -p 3000"
  },
  "dependencies": {
    "next": "14.2.3",
    "react": "18.2.0",
    "react-dom": "18.2.0",
    "swr": "^2.2.5"
  },
  "devDependencies": {
    "typescript": "^5.4.5",
    "@types/node": "^20.11.30",
    "@types/react": "^18.2.62",
    "@types/react-dom": "^18.2.19"
  }
}
JSON

cat > services/api/package.json <<'JSON'
{
  "name": "aqario-api",
  "private": true,
  "version": "1.0.0",
  "main": "dist/index.js",
  "type": "commonjs",
  "scripts": {
    "dev": "ts-node-dev --respawn --transpile-only src/index.ts",
    "build": "tsc",
    "start": "node dist/index.js"
  },
  "dependencies": {
    "cors": "^2.8.5",
    "express": "^4.19.2",
    "helmet": "^7.1.0",
    "express-rate-limit": "^7.3.1"
  },
  "devDependencies": {
    "ts-node-dev": "^2.0.0",
    "typescript": "^5.4.5"
  }
}
JSON

# 4) API بسيط (لو مش موجود)
[ -f services/api/src/index.ts ] || cat > services/api/src/index.ts <<'TS'
import express from "express";
import cors from "cors";
import helmet from "helmet";
import rateLimit from "express-rate-limit";
import fs from "fs";
import path from "path";

const app = express();
app.use(express.json());
app.use(helmet());
app.use(cors({ origin: "http://localhost:3000" }));
app.use(rateLimit({ windowMs: 60_000, limit: 120 }));

const dataPath = path.join(__dirname, "data.json");
const load = () => JSON.parse(fs.readFileSync(dataPath, "utf-8"));

app.get("/api/health", (_req, res) => res.json({ ok: true }));
app.get("/api/properties", (req, res) => {
  const q = (req.query.q as string || "").toLowerCase();
  let list = load();
  if (q) list = list.filter((p:any) =>
    p.title.toLowerCase().includes(q) ||
    (p.location?.address || "").toLowerCase().includes(q)
  );
  res.json(list);
});
app.get("/api/properties/:id", (req, res) => {
  const item = load().find((p:any) => p.id === req.params.id);
  if (!item) return res.status(404).json({ message: "Not Found" });
  res.json(item);
});

const PORT = Number(process.env.PORT || 4000);
app.listen(PORT, () => console.log(`API http://localhost:${PORT}`));
TS

[ -f services/api/src/data.json ] || cat > services/api/src/data.json <<'JSON'
[
  {
    "id": "p-101",
    "title": "شقة فاخرة — القاهرة الجديدة",
    "price": 2450000,
    "location": { "address": "التجمع الخامس، القاهرة" },
    "features": ["قريبة من الخدمات","جراج","أمن 24/7"],
    "images": ["/images/placeholder.jpg"]
  },
  {
    "id": "p-102",
    "title": "فيلا على البحر — الساحل الشمالي",
    "price": 7800000,
    "location": { "address": "قرية بيانكي، الساحل" },
    "features": ["مسبح","حديقة","مطل بحري"],
    "images": ["/images/placeholder.jpg"]
  }
]
JSON

# 5) web: دالة قاعدة API + placeholder صور (لمنع 404)
mkdir -p apps/web/public/images apps/web/src/lib
[ -f apps/web/src/lib/data.ts ] || cat > apps/web/src/lib/data.ts <<'TS'
export const apiBase = () =>
  process.env.NEXT_PUBLIC_API_URL?.replace(/\/$/,'') || "http://localhost:4000";
TS
printf '\x89PNG\r\n\x1a\n' > apps/web/public/images/logo.png
printf '\x89PNG\r\n\x1a\n' > apps/web/public/images/placeholder.jpg

# 6) تثبيت الحزم بالتسلسل الصحيح لتجنّب "Invalid hook call"
cd services/api && npm install && cd - >/dev/null
cd apps/web     && npm install && cd - >/dev/null

echo "✅ Cleanup done. Next steps:"
echo "1) شغّلي API:   cd services/api && npm run dev"
echo "2) شغّلي Web:   cd apps/web && NEXT_PUBLIC_API_URL=http://localhost:4000 npm run dev"
