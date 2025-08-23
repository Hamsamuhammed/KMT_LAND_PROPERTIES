#!/bin/bash
set -e

echo "[*] 🚀 Aqario Full Auto-Fix & Run"
ROOT=$(pwd)

#######################################
# 0. PREPARE
#######################################
mkdir -p $ROOT/services/api/src/{server,routes,controllers,models}
mkdir -p $ROOT/services/web/src/{lib,components/ui,app}
mkdir -p $ROOT/scripts

#######################################
# 1. API (Node/Express/TS)
#######################################
API=$ROOT/services/api

# package.json
cat > $API/package.json <<'EOF'
{
  "name": "aqario-api",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "tsx watch src/server/index.ts",
    "build": "tsc",
    "start": "node dist/server/index.js"
  },
  "dependencies": {
    "express": "^4.19.2",
    "cors": "^2.8.5",
    "helmet": "^7.1.0"
  },
  "devDependencies": {
    "tsx": "^4.19.2",
    "typescript": "^5.4.5"
  }
}
EOF

# tsconfig.json
cat > $API/tsconfig.json <<'EOF'
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "ESNext",
    "moduleResolution": "Node",
    "rootDir": "src",
    "outDir": "dist",
    "esModuleInterop": true,
    "forceConsistentCasingInFileNames": true,
    "skipLibCheck": true,
    "strict": false
  },
  "include": ["src"]
}
EOF

# index.ts
cat > $API/src/server/index.ts <<'EOF'
import express from "express";
import cors from "cors";
import helmet from "helmet";
import propertiesRouter from "../routes/properties.js";

const app = express();
app.use(cors());
app.use(helmet());
app.use(express.json());

app.get("/api/health", (_req, res) => res.json({ ok: true, uptime: process.uptime() }));

app.use("/api/properties", propertiesRouter);

const PORT = process.env.PORT || 4000;
app.listen(PORT, () => {
  console.log(`[API] Running on http://localhost:${PORT}`);
});
EOF

# properties.ts
cat > $API/src/routes/properties.ts <<'EOF'
import { Router } from "express";
const router = Router();

const properties = [
  { id: 1, title: "Luxury Apartment in New Cairo", price: 2500000, location: "New Cairo" },
  { id: 2, title: "Standalone Villa in Sheikh Zayed", price: 8000000, location: "Sheikh Zayed" }
];

router.get("/", (_req, res) => res.json(properties));

export default router;
EOF

#######################################
# 2. WEB (Next.js + TS)
#######################################
WEB=$ROOT/services/web

# package.json
cat > $WEB/package.json <<'EOF'
{
  "name": "aqario-web",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start"
  },
  "dependencies": {
    "next": "14.2.5",
    "react": "18.3.1",
    "react-dom": "18.3.1"
  }
}
EOF

# next.config.js
cat > $WEB/next.config.js <<'EOF'
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true
};
export default nextConfig;
EOF

# env
echo "NEXT_PUBLIC_API_URL=http://localhost:4000/api" > $WEB/.env.local

# data.ts
cat > $WEB/src/lib/data.ts <<'EOF'
export async function fetchProperties() {
  try {
    const res = await fetch(process.env.NEXT_PUBLIC_API_URL + "/properties");
    if (!res.ok) throw new Error("API not ready");
    return await res.json();
  } catch (err) {
    console.error("fetchProperties error:", err);
    return [];
  }
}
EOF

# Card.tsx
cat > $WEB/src/components/ui/Card.tsx <<'EOF'
export default function Card({ title, price, location }: { title: string; price: number; location: string }) {
  return (
    <div className="border p-4 rounded-xl shadow-sm bg-white">
      <h3 className="font-bold">{title}</h3>
      <p className="text-green-600">{price.toLocaleString()} EGP</p>
      <p className="text-gray-500 text-sm">{location}</p>
    </div>
  );
}
EOF

# page.tsx
cat > $WEB/src/app/page.tsx <<'EOF'
"use client";
import { useEffect, useState } from "react";
import { fetchProperties } from "@/lib/data";
import Card from "@/components/ui/Card";

export default function Page() {
  const [properties, setProperties] = useState<any[]>([]);

  useEffect(() => {
    fetchProperties().then(setProperties);
  }, []);

  return (
    <main className="p-6">
      <h1 className="text-2xl font-bold mb-4">🏡 Aqario Properties</h1>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {properties.map((p) => (
          <Card key={p.id} title={p.title} price={p.price} location={p.location} />
        ))}
      </div>
    </main>
  );
}
EOF

#######################################
# 3. START-ALL
#######################################
cat > $ROOT/scripts/start-all.sh <<'EOF'
#!/bin/bash
set -e
echo "[*] Starting Aqario API + Web..."
npx concurrently \
  "npm --prefix services/api run dev" \
  "npm --prefix services/web run dev"
EOF
chmod +x $ROOT/scripts/start-all.sh

#######################################
# 4. INSTALL DEPS
#######################################
echo "[*] 📦 Installing dependencies..."
cd $API && npm install
cd $WEB && npm install
cd $ROOT

echo "[*] ✅ All fixed. Run: ./scripts/start-all.sh"
