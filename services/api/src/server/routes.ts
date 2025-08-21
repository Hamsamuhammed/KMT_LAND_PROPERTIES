import { Router } from "express";
import { listProperties, getProperty } from "../services/property.js";
import { LeadSchema } from "../shared/schema.js";

const r = Router();

r.get("/health", (_req, res) => res.json({ ok: true }));

r.get("/properties", (req, res) => {
  const items = listProperties(req.query);
  res.json({ items, count: items.length });
});

r.get("/properties/:id", (req, res) => {
  const p = getProperty(req.params.id);
  if (!p) return res.status(404).json({ error: "Not found" });
  res.json(p);
});

r.post("/integrations/lead", (req, res) => {
  const parsed = LeadSchema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json(parsed.error.format());
  
  // TODO: persist in real DB (here just log)
  console.log("[Lead]", parsed.data);
  res.json({ ok: true });
});

export default r;