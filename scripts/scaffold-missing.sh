#!/bin/bash
set -e

echo "[*] Scaffolding missing files for Aqario…"
ROOT=~/Aqario

# --- API FIX ---
API_DIR=$ROOT/services/api
mkdir -p $API_DIR/src/server

cat > $API_DIR/src/server/index.ts <<'EOF'
import express from "express";
import cors from "cors";

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json());

// Health check
app.get("/api/health", (req, res) => {
  res.json({ status: "ok", uptime: process.uptime() });
});

// Example route
app.get("/api/properties", (req, res) => {
  res.json([
    { id: 1, title: "Test Apartment", price: 2000000 },
    { id: 2, title: "Villa Sample", price: 5000000 }
  ]);
});

app.listen(PORT, () => {
  console.log(`[API] Running on http://localhost:${PORT}`);
});
EOF

echo "[+] API index.ts scaffolded"

# --- WEB FIX ---
WEB_DIR=$ROOT/apps/web
mkdir -p $WEB_DIR/src/lib

cat > $WEB_DIR/src/lib/data.ts <<'EOF'
export async function fetchProperties() {
  try {
    const res = await fetch("http://localhost:4000/api/properties");
    if (!res.ok) throw new Error("API not available");
    return await res.json();
  } catch (e) {
    console.error("fetchProperties error:", e);
    return [];
  }
}
EOF

echo "[+] Web data.ts scaffolded"

echo "[*] All missing files generated ✅"
