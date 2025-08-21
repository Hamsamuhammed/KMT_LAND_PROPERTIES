import fs from "node:fs";
import path from "node:path";
import { Property } from "../shared/types.js";
import { PropertyQuerySchema } from "../shared/schema.js";

const dataPath = path.join(process.cwd(), "data", "properties.json");

export function listProperties(query: unknown): Property[] {
  const parsed = PropertyQuerySchema.parse(query);
  const all: Property[] = JSON.parse(fs.readFileSync(dataPath, "utf8"));
  
  return all.filter((p) => {
    if (parsed.q) {
      const q = parsed.q.toLowerCase();
      if (!(`${p.title} ${p.location} ${p.description}`.toLowerCase().includes(q))) return false;
    }
    if (parsed.type && p.type !== parsed.type) return false;
    if (parsed.status && p.status !== parsed.status) return false;
    if (parsed.minPrice && (p.price ?? 0) < parsed.minPrice) return false;
    if (parsed.maxPrice && (p.price ?? 0) > parsed.maxPrice) return false;
    return true;
  });
}

export function getProperty(id: string): Property | undefined {
  const all: Property[] = JSON.parse(fs.readFileSync(dataPath, "utf8"));
  return all.find(p => p.id === id);
}