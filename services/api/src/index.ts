import express from "express";
import cors from "cors";
import fs from "fs";
import path from "path";

const app = express();
app.use(cors());
app.use(express.json());

const PORT = Number(process.env.PORT || 4000);
const dataPath = path.join(__dirname, "data.json");
const load = () => JSON.parse(fs.readFileSync(dataPath, "utf-8"));

app.get("/api/health", (_req, res) => res.json({ ok: true }));
app.get("/api/properties", (_req, res) => res.json(load()));
app.get("/api/properties/:id", (req, res) => {
  const item = load().find((p: any) => p.id === req.params.id);
  if (!item) return res.status(404).json({ message: "Not Found" });
  res.json(item);
});

app.listen(PORT, () => console.log(`API running on http://localhost:${PORT}`));
